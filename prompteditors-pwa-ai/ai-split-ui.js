(function () {
  const modules = ["角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理"];
  const $ = id => document.getElementById(id);

  async function loadPromptData() {
    const response = await fetch("data/prompt-data.json", { cache: "no-store" });
    if (!response.ok) throw new Error("無法讀取分類資料");
    return response.json();
  }

  function fillEditors(modulesData) {
    for (const module of modules) {
      const editor = $("semiModule_" + module);
      if (!editor) continue;
      const value = Array.isArray(modulesData?.[module]) ? modulesData[module] : [];
      editor.value = value.map(item => String(item).trim()).filter(Boolean).join("\n");
    }
  }

  function setSelectValue(select, value) {
    if (!select || !value) return false;
    const option = [...select.options].find(item => item.value === value || item.text === value);
    if (!option) return false;
    select.value = option.value;
    select.dispatchEvent(new Event("change", { bubbles: true }));
    return true;
  }

  function fallbackSplit(source) {
    if (!window.SemiAutoCore) return;
    fillEditors(window.SemiAutoCore.splitPromptToDraft(source, modules));
  }

  async function aiSplit() {
    const source = $("semiSource")?.value?.trim();
    const note = $("semiGuessNote");
    if (!source) {
      if (note) note.textContent = "請先貼上提示詞。";
      return;
    }

    const button = $("semiAiSplitBtn");
    if (button) button.disabled = true;
    if (note) note.textContent = "AI 拆解中...";

    try {
      const promptData = await loadPromptData();
      const response = await fetch("/api/ai-split", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ prompt: source, promptData })
      });
      if (!response.ok) {
        const text = await response.text();
        try {
          const error = JSON.parse(text);
          throw new Error(error.message || text);
        } catch {
          throw new Error(text || "AI API 回應失敗");
        }
      }
      const result = await response.json();

      setSelectValue($("semiCategorySelect"), result.category);
      setTimeout(() => setSelectValue($("semiScenarioSelect"), result.scenario), 0);
      if ($("semiJsonKey")) $("semiJsonKey").value = result.key || result.scenario || "";
      fillEditors(result.modules);
      if (note) note.textContent = "AI 已完成分類與八大模組拆解，請人工校正後產出 JSON。";
    } catch (error) {
      fallbackSplit(source);
      const message = error.message === "Failed to fetch"
        ? "AI 後端未啟動；請改用 local-ai-server.mjs 或 Firebase emulator。"
        : (error.message || error);
      if (note) note.textContent = "AI 拆解失敗，已退回關鍵字拆解。原因：" + message;
    } finally {
      if (button) button.disabled = false;
    }
  }

  function bind() {
    const button = $("semiAiSplitBtn");
    if (button) button.addEventListener("click", aiSplit);
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", bind);
  else bind();
})();
