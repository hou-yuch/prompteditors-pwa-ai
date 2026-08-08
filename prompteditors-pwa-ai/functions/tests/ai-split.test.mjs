import assert from "node:assert/strict";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const core = require("../ai-split-core.js");

const promptData = {
  "1. 【職場公文與郵件】": ["寫拒絕信/道歉信", "向主管進度回報"],
  "4. 【程式學習與入門】": ["初學者程式概念教學"]
};

const schema = core.createSchema(promptData);
assert.equal(JSON.stringify(schema.required), JSON.stringify(["category", "scenario", "key", "modules"]));
assert.equal(schema.properties.modules.required.length, 8);
assert.ok(schema.properties.category.enum.includes("1. 【職場公文與郵件】"));

const result = core.validateAiResult(
  {
    category: "1. 【職場公文與郵件】",
    scenario: "寫拒絕信/道歉信",
    key: "拒絕信|道歉信",
    modules: {
      "角色": ["你是一位商務文字顧問。"],
      "背景": [],
      "任務": ["請改寫拒絕信。"]
    }
  },
  promptData
);

assert.equal(result.category, "1. 【職場公文與郵件】");
assert.equal(result.scenario, "寫拒絕信/道歉信");
assert.equal(JSON.stringify(Object.keys(result.modules)), JSON.stringify(core.MODULES));
assert.equal(JSON.stringify(result.modules["限制"]), JSON.stringify([]));

assert.throws(
  () => core.validateAiResult(
    { category: "不存在", scenario: "寫拒絕信/道歉信", key: "x", modules: {} },
    promptData
  ),
  /category/
);
