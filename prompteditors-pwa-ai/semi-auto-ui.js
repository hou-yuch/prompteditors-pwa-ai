(function () {
  const modules = ["角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理"];
  const $ = id => document.getElementById(id);

  function fillEditorsFromSource() {
    const source = $("semiSource")?.value?.trim();
    if (!source || !window.SemiAutoCore) return;
    const draft = window.SemiAutoCore.splitPromptToDraft(source, modules);
    for (const module of modules) {
      const editor = $("semiModule_" + module);
      if (editor) editor.value = (draft[module] || []).join("\n");
    }
    const note = $("semiGuessNote");
    if (note) note.textContent += " 已依關鍵字完成八大模組初步拆解，請再人工校正。";
  }

  function bind() {
    const guessBtn = $("semiGuessBtn");
    if (guessBtn) guessBtn.addEventListener("click", fillEditorsFromSource);
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", bind);
  else bind();
})();
