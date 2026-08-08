(function () {
  const aiModulePrompt = `你是 PromptEditors 的八大模組拆解助理。

任務：

請根據我提供的「原始提示詞」，只拆解成 PromptEditors 的八大模組 JSON。

重要規則：

1. 不要判斷主類別。
2. 不要判斷具體情境。
3. 不要產生 scenario key。
4. 不要參考 prompt-data.json。
5. 不要輸出可直接合併到 scenario-intent-config.json 的外層情境 key。
6. 只輸出八大模組本身。
7. 八大模組名稱必須完全如下，不可更改：
   - 角色
   - 背景
   - 任務
   - 限制
   - 格式
   - 語氣
   - 法律
   - 倫理
8. 每個模組的值都必須是字串陣列。
9. 如果原始提示詞沒有適合放入某個模組的內容，該模組請輸出空陣列 []。
10. 不要自行補充原始提示詞沒有的法律、倫理、限制、格式或其他內容。
11. 不要把空白內容寫成「無」、「未提供」、「不適用」。
12. 若同一句內容同時符合多個模組，只放入最主要的一個模組，不要重複放入多個模組。
13. 若無法判斷內容應放入哪個模組，請優先放入「任務」。
14. 所有內容使用繁體中文。
15. 只輸出合法 JSON。
16. 不要 Markdown。
17. 不要說明文字。
18. 不要註解。
19. JSON 必須能通過 JSON.parse()。
20. 不得有尾逗號。

輸出格式必須如下：

{
  "角色": [],
  "背景": [],
  "任務": [],
  "限制": [],
  "格式": [],
  "語氣": [],
  "法律": [],
  "倫理": []
}

原始提示詞如下：

【請在這裡貼上原始提示詞】`;

  const $ = id => document.getElementById(id);

  function setNote(text) {
    const note = $("semiGuessNote");
    if (note) note.textContent = text;
  }

  async function copyText(text) {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(text);
      return true;
    }
    return false;
  }

  async function showAiPrompt(event) {
    event.preventDefault();
    event.stopImmediatePropagation();
    const source = $("semiSource");
    if (source) {
      source.value = aiModulePrompt;
      source.focus();
      source.select();
    }
    const copied = await copyText(aiModulePrompt).catch(() => false);
    setNote(copied
      ? "已產生並複製 AI 拆解提示詞。請貼到外部 AI，取得 JSON 檔後用「匯入 AI 模組 JSON」。"
      : "已產生 AI 拆解提示詞。請手動複製後貼到外部 AI。");
  }

  function refreshSemiAutoLabels() {
    const source = $("semiSource");
    const sourceLabel = source?.closest("label")?.querySelector("span");
    if (sourceLabel) sourceLabel.textContent = "半自動化操作說明 / AI 拆解提示詞";
    if (source) {
      source.placeholder = [
        "操作流程：",
        "1. 按「AI拆解提示詞」複製提示詞到外部 AI。",
        "2. 將外部 AI 產出的 JSON 存成 .json 檔。",
        "3. 手動選類別與情境。",
        "4. 選擇 AI 模組 JSON 檔並按「匯入 AI 模組 JSON」。",
        "5. 檢查八大模組內容。",
        "6. 按「產出 JSON」只是預覽，不會寫入維護資料。",
        "7. 按「套用到維護資料」才會真正增加到該情境模組。",
        "8. 回主畫面重新選該情境，應可看到新增項次。",
        "9.「關鍵字拆解」是沒有外部 AI 時的備援功能。"
      ].join("\n");
    }
    if ($("semiAiSplitBtn")) $("semiAiSplitBtn").textContent = "AI拆解提示詞";
    if ($("semiGuessBtn")) $("semiGuessBtn").textContent = "關鍵字備援拆解";
    if ($("semiCopyJsonBtn")) $("semiCopyJsonBtn").textContent = "複製產出 JSON";
  }

  function showApplyFeedback() {
    const scenario = $("semiScenarioSelect")?.value || $("semiJsonKey")?.value || "";
    setTimeout(() => {
      setNote(scenario
        ? `已套用到維護資料。請回主畫面重新選擇「${scenario}」確認新增項次。`
        : "已套用到維護資料。請回主畫面重新選擇情境確認新增項次。");
    }, 0);
  }

  function bind() {
    refreshSemiAutoLabels();
    $("semiAiSplitBtn")?.addEventListener("click", showAiPrompt, true);
    $("semiApplyJsonBtn")?.addEventListener("click", showApplyFeedback);
    $("semiAutoBtn")?.addEventListener("click", () => setTimeout(refreshSemiAutoLabels, 0));
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", bind);
  else bind();
})();
