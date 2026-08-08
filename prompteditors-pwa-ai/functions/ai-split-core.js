const MODULES = ["角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理"];

function normalizePromptData(promptData) {
  if (!promptData || typeof promptData !== "object" || Array.isArray(promptData)) return {};
  const clean = {};
  for (const [category, scenarios] of Object.entries(promptData)) {
    if (!Array.isArray(scenarios)) continue;
    clean[String(category)] = scenarios.map(String).filter(Boolean).slice(0, 80);
  }
  return clean;
}

function createSchema(promptData) {
  const categories = Object.keys(promptData);
  const allScenarios = [...new Set(Object.values(promptData).flat())];
  const moduleProperties = Object.fromEntries(MODULES.map(module => [
    module,
    {
      type: "array",
      items: { type: "string" }
    }
  ]));

  const schema = {
    type: "object",
    additionalProperties: false,
    properties: {
      category: categories.length ? { type: "string", enum: categories } : { type: "string" },
      scenario: allScenarios.length ? { type: "string", enum: allScenarios } : { type: "string" },
      key: { type: "string" },
      modules: {
        type: "object",
        additionalProperties: false,
        properties: moduleProperties,
        required: MODULES
      }
    },
    required: ["category", "scenario", "key", "modules"]
  };
  return schema;
}

function buildSystemPrompt(promptData) {
  return [
    "你是 PromptEditors 的提示詞結構化助理。",
    "請把使用者貼上的提示詞拆成固定八大模組：角色、背景、任務、限制、格式、語氣、法律、倫理。",
    "請從提供的 Category / Scenario 清單中選出最接近的一組；不要自創不在清單內的 category 或 scenario。",
    "key 應是可放入 ScenarioIntentConfig.json 的情境 key，可用 scenario，或以 | 串接 2 到 4 個代表性關鍵字。",
    "每個模組輸出 string array；沒有明確內容時輸出空陣列。",
    "不要輸出解釋文字，只輸出符合 schema 的資料。",
    "可用分類資料：",
    JSON.stringify(promptData)
  ].join("\n");
}

function extractResponseText(payload) {
  if (typeof payload?.output_text === "string") return payload.output_text;
  const texts = [];
  for (const item of payload?.output || []) {
    for (const content of item?.content || []) {
      if (content?.type === "output_text" && typeof content.text === "string") texts.push(content.text);
      if (typeof content?.text === "string") texts.push(content.text);
    }
  }
  return texts.join("\n");
}

function validateAiResult(result, promptData) {
  if (!result || typeof result !== "object") throw new Error("AI 回傳不是物件");
  const categories = Object.keys(promptData);
  if (categories.length && !categories.includes(result.category)) throw new Error("AI 回傳 category 不在清單內");
  if (!Array.isArray(promptData[result.category]) || !promptData[result.category].includes(result.scenario)) {
    throw new Error("AI 回傳 scenario 不屬於 category");
  }
  if (!result.key || typeof result.key !== "string") result.key = result.scenario;
  if (!result.modules || typeof result.modules !== "object") result.modules = {};
  for (const module of MODULES) {
    result.modules[module] = Array.isArray(result.modules[module])
      ? result.modules[module].map(item => String(item).trim()).filter(Boolean)
      : [];
  }
  return {
    category: result.category,
    scenario: result.scenario,
    key: result.key.trim(),
    modules: Object.fromEntries(MODULES.map(module => [module, result.modules[module]]))
  };
}

async function callOpenAiSplit({ prompt, promptData, apiKey, model }) {
  if (!apiKey) throw new Error("OPENAI_API_KEY 未設定");
  const cleanPromptData = normalizePromptData(promptData);
  const response = await fetch("https://api.openai.com/v1/responses", {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${apiKey}`,
      "Content-Type": "application/json"
    },
    body: JSON.stringify({
      model,
      input: [
        { role: "system", content: buildSystemPrompt(cleanPromptData) },
        { role: "user", content: String(prompt || "").slice(0, 12000) }
      ],
      text: {
        format: {
          type: "json_schema",
          name: "prompteditors_ai_split",
          strict: true,
          schema: createSchema(cleanPromptData)
        }
      }
    })
  });

  const payload = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(payload?.error?.message || `OpenAI API HTTP ${response.status}`);
  const text = extractResponseText(payload);
  if (!text) throw new Error("OpenAI API 未回傳文字內容");
  return validateAiResult(JSON.parse(text), cleanPromptData);
}

module.exports = {
  MODULES,
  buildSystemPrompt,
  callOpenAiSplit,
  createSchema,
  normalizePromptData,
  validateAiResult
};
