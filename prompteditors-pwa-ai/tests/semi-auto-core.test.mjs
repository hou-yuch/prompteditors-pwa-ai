import assert from "node:assert/strict";
import fs from "node:fs/promises";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

async function loadCore() {
  const code = await fs.readFile(path.join(root, "semi-auto-core.js"), "utf8");
  const sandbox = { window: {} };
  vm.createContext(sandbox);
  vm.runInContext(code, sandbox, { filename: "semi-auto-core.js" });
  return sandbox.window.SemiAutoCore;
}

export async function runTests() {
  const core = await loadCore();
  const modules = ["角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理"];
  const promptData = {
    "1. 【職場公文與郵件】": ["寫拒絕信/道歉信", "向主管進度回報"],
    "4. 【程式學習與入門】": ["初學者程式概念教學"]
  };

  const guess = core.guessCategoryScenario(
    "請幫我寫一封拒絕信，語氣要專業並保留合作空間。",
    promptData
  );
  assert.equal(guess.category, "1. 【職場公文與郵件】");
  assert.equal(guess.scenario, "寫拒絕信/道歉信");
  assert.ok(guess.score > 0);

  const draft = core.createEmptyDraft(modules);
  core.addLinesToModule(draft, "角色", "你是一位商務文字顧問。\n\n你熟悉危機溝通。");
  core.addLinesToModule(draft, "限制", "- 不得承諾無法做到的事\n- 必須使用繁體中文");
  assert.equal(JSON.stringify(draft["角色"]), JSON.stringify(["你是一位商務文字顧問。", "你熟悉危機溝通。"]));
  assert.equal(JSON.stringify(draft["限制"]), JSON.stringify(["不得承諾無法做到的事", "必須使用繁體中文"]));

  const jsonText = core.buildScenarioJson("拒絕信|道歉信", draft, modules);
  const parsed = JSON.parse(jsonText);
  assert.equal(JSON.stringify(Object.keys(parsed["拒絕信|道歉信"])), JSON.stringify(modules));
  assert.equal(parsed["拒絕信|道歉信"]["角色"][0], "你是一位商務文字顧問。");

  const splitDraft = core.splitPromptToDraft(
    "【角色】\n你是一位資深公文顧問。\n【任務】\n請協助改寫拒絕信。\n【限制】\n不得承諾無法做到的事。\n【格式】\n請用條列輸出。",
    modules
  );
  assert.equal(splitDraft["角色"][0], "你是一位資深公文顧問。");
  assert.equal(splitDraft["任務"][0], "請協助改寫拒絕信。");
  assert.equal(splitDraft["限制"][0], "不得承諾無法做到的事。");
  assert.equal(splitDraft["格式"][0], "請用條列輸出。");

  const keywordDraft = core.splitPromptToDraft(
    "你是一位資安稽核顧問。\n背景：我要建立教育訓練教材。\n請產出課程大綱。\n不得捏造法規。\n語氣要專業務實。",
    modules
  );
  assert.equal(keywordDraft["角色"][0], "你是一位資安稽核顧問。");
  assert.equal(keywordDraft["背景"][0], "我要建立教育訓練教材。");
  assert.equal(keywordDraft["任務"][0], "請產出課程大綱。");
  assert.equal(keywordDraft["限制"][0], "不得捏造法規。");
  assert.equal(keywordDraft["語氣"][0], "語氣要專業務實。");
}

await runTests();
