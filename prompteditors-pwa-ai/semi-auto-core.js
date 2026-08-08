(function () {
  const stripPrefix = text => String(text || "").replace(/^\s*[-*•\d.、)）]+/, "").trim();
  const normalize = text => String(text || "").toLowerCase().replace(/\s+/g, "");

  function createEmptyDraft(modules) {
    return Object.fromEntries(modules.map(module => [module, []]));
  }

  function addLinesToModule(draft, module, text) {
    if (!draft[module]) draft[module] = [];
    const lines = String(text || "")
      .split(/\r?\n/)
      .map(stripPrefix)
      .filter(Boolean);
    for (const line of lines) {
      if (!draft[module].includes(line)) draft[module].push(line);
    }
    return draft;
  }

  function detectModule(line, modules) {
    const clean = stripPrefix(line).replace(/[【】\[\]]/g, "").trim();
    const heading = clean.match(/^(角色|背景|任務|限制|格式|語氣|法律|倫理)\s*[：:]/);
    if (heading) return { module: heading[1], text: clean.replace(/^(角色|背景|任務|限制|格式|語氣|法律|倫理)\s*[：:]/, "").trim() };
    if (modules.includes(clean)) return { module: clean, text: "" };
    if (/^你是|^你是一位|擔任|扮演/.test(clean)) return { module: "角色", text: clean };
    if (/^背景|我需要|我要|目前|情境|目標/.test(clean)) return { module: "背景", text: clean.replace(/^背景\s*[：:]/, "").trim() };
    if (/^請|協助|產出|生成|建立|撰寫|改寫|分析|整理|設計/.test(clean)) return { module: "任務", text: clean };
    if (/不得|不要|不可|必須|限制|避免|禁止|不能|需確認|若資訊不足/.test(clean)) return { module: "限制", text: clean.replace(/^限制\s*[：:]/, "").trim() };
    if (/格式|表格|條列|JSON|Markdown|輸出|呈現/.test(clean)) return { module: "格式", text: clean.replace(/^格式\s*[：:]/, "").trim() };
    if (/語氣|口吻|風格|專業|務實|友善|正式|精簡/.test(clean)) return { module: "語氣", text: clean.replace(/^語氣\s*[：:]/, "").trim() };
    if (/法律|法規|著作權|個資|授權|合規|違法|侵權/.test(clean)) return { module: "法律", text: clean.replace(/^法律\s*[：:]/, "").trim() };
    if (/倫理|歧視|誤導|捏造|尊重|公平|透明|弱勢/.test(clean)) return { module: "倫理", text: clean.replace(/^倫理\s*[：:]/, "").trim() };
    return { module: "", text: clean };
  }

  function isExplicitModuleLine(line) {
    return /^[【\[]?(角色|背景|任務|限制|格式|語氣|法律|倫理)[】\]]?\s*[：:]?\s*/.test(stripPrefix(line));
  }

  function splitPromptToDraft(input, modules) {
    const draft = createEmptyDraft(modules);
    let currentModule = "";
    let explicitBlock = false;
    const lines = String(input || "").split(/\r?\n/).map(line => line.trim()).filter(Boolean);
    for (const line of lines) {
      if (currentModule && explicitBlock && !isExplicitModuleLine(line)) {
        addLinesToModule(draft, currentModule, line);
        continue;
      }
      const detected = detectModule(line, modules);
      if (detected.module) {
        currentModule = detected.module;
        explicitBlock = isExplicitModuleLine(line) && !detected.text;
        if (detected.text) addLinesToModule(draft, currentModule, detected.text);
        continue;
      }
      if (currentModule) addLinesToModule(draft, currentModule, detected.text);
      else addLinesToModule(draft, "任務", detected.text);
    }
    return draft;
  }

  function scenarioTokens(category, scenario) {
    const raw = `${category} ${scenario}`;
    const tokens = raw
      .split(/[|/／、，,。．.（）()【】\[\]\s]+/)
      .map(token => token.trim())
      .filter(token => token.length >= 2 && !/^\d+$/.test(token));
    return [...new Set(tokens.flatMap(token => {
      const trimmed = token.replace(/^(寫|做|產生|建立|設計|撰寫|製作|整理)/, "");
      return trimmed && trimmed !== token ? [token, trimmed] : [token];
    }))];
  }

  function scoreScenario(input, category, scenario) {
    const haystack = normalize(input);
    let score = 0;
    const compactScenario = normalize(scenario);
    if (compactScenario && haystack.includes(compactScenario)) score += 20;
    for (const token of scenarioTokens(category, scenario)) {
      if (haystack.includes(normalize(token))) score += token.length >= 4 ? 4 : 2;
    }
    return score;
  }

  function guessCategoryScenario(input, promptData) {
    let best = { category: "", scenario: "", score: 0 };
    for (const [category, scenarios] of Object.entries(promptData || {})) {
      for (const scenario of scenarios || []) {
        const score = scoreScenario(input, category, scenario);
        if (score > best.score) best = { category, scenario, score };
      }
    }
    if (!best.category) {
      const firstCategory = Object.keys(promptData || {})[0] || "";
      best = { category: firstCategory, scenario: (promptData[firstCategory] || [])[0] || "", score: 0 };
    }
    return best;
  }

  function buildScenarioJson(key, draft, modules) {
    const scenarioKey = String(key || "").trim();
    if (!scenarioKey) throw new Error("JSON 情境 Key 不可空白");
    const body = createEmptyDraft(modules);
    for (const module of modules) {
      body[module] = Array.isArray(draft[module])
        ? draft[module].map(text => String(text).trim()).filter(Boolean)
        : [];
    }
    return JSON.stringify({ [scenarioKey]: body }, null, 2);
  }

  window.SemiAutoCore = {
    addLinesToModule,
    buildScenarioJson,
    createEmptyDraft,
    guessCategoryScenario,
    splitPromptToDraft
  };
})();
