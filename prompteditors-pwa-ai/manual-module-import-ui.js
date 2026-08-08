(function () {
  const modules = ["角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理"];
  const $ = id => document.getElementById(id);

  function moduleObjectFromJson(value) {
    if (!value || typeof value !== "object" || Array.isArray(value)) {
      throw new Error("JSON 必須是物件");
    }
    if (value.modules && typeof value.modules === "object" && !Array.isArray(value.modules)) {
      return value.modules;
    }
    if (modules.some(module => Object.prototype.hasOwnProperty.call(value, module))) {
      return value;
    }
    const entries = Object.entries(value);
    if (entries.length === 1 && entries[0][1] && typeof entries[0][1] === "object" && !Array.isArray(entries[0][1])) {
      return entries[0][1];
    }
    throw new Error("找不到八大模組內容");
  }

  function normalizeModuleLines(value) {
    if (Array.isArray(value)) return value.map(item => String(item).trim()).filter(Boolean);
    if (typeof value === "string") return value.split(/\r?\n/).map(item => item.trim()).filter(Boolean);
    return [];
  }

  function fillEditors(moduleObject) {
    for (const module of modules) {
      const editor = $("semiModule_" + module);
      if (editor) editor.value = normalizeModuleLines(moduleObject[module]).join("\n");
    }
  }

  async function importModules() {
    const file = $("semiImportModulesFile")?.files?.[0];
    const note = $("semiGuessNote");
    if (!file) {
      if (note) note.textContent = "請先選擇 AI 產出的模組 JSON 檔。";
      return;
    }
    try {
      const json = JSON.parse(await file.text());
      fillEditors(moduleObjectFromJson(json));
      if (note) note.textContent = "已匯入 AI 模組 JSON。請確認手動類別、手動情境與 JSON 情境 Key 後，再產出 JSON。";
    } catch (error) {
      if (note) note.textContent = "AI 模組 JSON 匯入失敗：" + (error.message || error);
    }
  }

  function bind() {
    const button = $("semiImportModulesBtn");
    if (button) button.addEventListener("click", importModules);
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", bind);
  else bind();
})();
