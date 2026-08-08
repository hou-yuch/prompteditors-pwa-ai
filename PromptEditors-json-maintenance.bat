<# :

@echo off  

cd /d "%~dp0"



:: 自動提權

fltmc >nul 2>&1 || (

    PowerShell Start-Process -FilePath "%0" -Verb RunAs

    exit /b

)



:: 執行 PowerShell (指定 UTF8)，並將本檔完整路徑傳入 PowerShell 區塊
powershell -NoProfile -ExecutionPolicy Bypass -Command "$Script:SourceFilePath = '%~f0'; Invoke-Expression ([System.IO.File]::ReadAllText($Script:SourceFilePath, [System.Text.Encoding]::UTF8))"


echo 按任意鍵退出 --------
Pause>nul

exit /b   

#>



# ==========================================
# 提示詞編輯器 - 20大類別與8模塊終極整合版 (回復原規劃：預設不勾選版)
# ==========================================

try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    # ------------------------------------------
    # 1. 初始化 20 類別與完整情境資料結構 (變動小，硬編碼保留以維持最優效能與穩定度)
    # ------------------------------------------
    $Script:PromptData = [ordered]@{
        "1. 【職場公文與郵件】" = @("寫拒絕信/道歉信", "向主管進度回報", "粗魯草稿改成專業商務郵件", "跨部門協調溝通郵件", "會議邀請與議程通知", "專案延期說明與補救方案", "客戶抱怨回覆信", "催辦事項但保持禮貌", "請假/調班/遠端工作申請", "正式公文語氣修飾", "公告通知撰寫", "將口語訊息改寫成正式信件")
        "2. 【報告與文案撰寫】" = @("活動企劃書大綱", "產品推廣與行銷文案", "週報/月報商務摘要", "社群平台(FB/IG/Threads)貼文", "新聞稿撰寫", "品牌故事撰寫", "產品介紹頁文案", "電子報內容撰寫", "銷售頁 Landing Page 文案", "部落格文章大綱", "教學文章撰寫", "將草稿改寫成高說服力文案")
        "3. 【文字摘要與翻譯】" = @("長篇文章萃取條列重點", "中英文專業對譯", "專業技術名詞白話解釋", "會議逐字稿摘要", "PDF/文件重點整理", "文章改寫成簡報重點", "法規/合約文字白話摘要", "英文信件翻譯成自然中文", "中文內容翻譯成商務英文", "將艱澀內容改成國中生能懂", "比較兩份文件差異", "萃取待辦事項與決策結論")
        "4. 【程式學習與入門】" = @("看不懂的程式碼解釋", "Excel進階公式(VLOOKUP/XLOOKUP)生成", "自動化小腳本(PowerShell/Python)撰寫", "程式錯誤訊息解讀", "程式碼除錯建議", "初學者程式概念教學", "將程式碼加上註解", "重構低效率程式碼", "產生測試資料", "撰寫單元測試範例", "API 呼召範例", "資料夾/檔案批次處理腳本")
        "5. 【簡報大綱與架構】" = @("主題式PPT逐頁大綱生成", "商業提案簡報架構設計", "技術宣導專案簡報規劃", "教育訓練簡報大綱", "主管簡報三分鐘版", "簡報開場與結尾設計", "簡報頁面標題優化", "將報告轉成簡報架構", "產品發表簡報規劃", "專案成果簡報", "問題分析簡報", "簡報講稿撰寫")
        "6. 【生活規劃與旅遊】" = @("多天期國內外旅遊行程規劃", "個人化每日健身運動菜單", "健康飲食與減重計畫建議", "親子旅遊行程安排", "長輩友善旅遊規劃", "自由行交通動線規劃", "旅遊行李清單", "預算控管表規劃", "每日時間管理計畫", "居家整理與斷捨離計畫", "家庭聚會活動安排", "節日送禮建議")
        "7. 【語音/影音腳本】" = @("YouTube主題影片詳細腳本", "TikTok/短影音開頭吸睛企劃", "Podcast節目訪談大綱", "短影音分鏡腳本", "旁白稿撰寫", "直播流程規劃", "影片標題與縮圖文字", "Reels/Shorts 口播稿", "教學影片腳本", "產品開箱影片腳本", "訪談問題設計", "影片結尾 CTA 設計")
        "8. 【學習與讀書筆記】" = @("學術/專業概念白話文家教", "英文單字複習卡與例句生成", "讀書心得與核心重點提煉", "考試重點整理", "選擇題與解析產生", "申論題擬答", "學習計畫表", "錯題分析", "名詞解釋整理", "章節摘要", "費曼學習法解釋", "用表格比較相似概念")
        "9. 【創意與腦力激盪】" = @("新店面/新產品 Brand 命名", "節慶活動主題與企劃點子", "交換禮物與創意點子激盪", "課程名稱發想", "專案名稱發想", "品牌 Slogan 發想", "活動標語設計", "故事情節發想", "角色設定發想", "廣告創意腳本", "產品包裝概念", "用六頂思考帽進行創意討論")
        "10.【面試與求職準備】" = @("中英文履歷優化與修改", "模擬特定職缺面試官提問", "求職自薦信(Cover Letter)撰寫", "自我介紹一分鐘版本", "STAR 法則面試回答", "轉職動機包裝", "離職原因回答", "薪資談判話術", "職涯轉型分析", "LinkedIn 個人簡介優化", "面試後感謝信", "履歷關鍵字優化")
        "11.【日常疑難雜症解答】" = @("廚房烘焙與料理計量換算", "常用家電故障初步排查", "合約條款與法律字眼白話解讀", "手機/電腦簡易故障排除", "購物前規格比較", "保險/貸款條款白話理解", "租屋注意事項整理", "裝修需求清單", "家用網路故障排查", "生活行政文件準備", "長輩數位工具教學", "日常決策優缺點分析")
        "12.【會議紀錄與專案管理】" = @("會議紀錄整理", "會議逐字稿轉成決議與待辦", "專案時程規劃", "WBS 工作分解", "風險清單與因應策略", "專案里程碑設計", "每日站會摘要", "任務優先順序排序", "RACI 權責分工表", "專案狀態報告", "問題追蹤表", "專案復盤檢討")
        "13.【資料分析與表格處理】" = @("Excel資料清理步驟", "CSV資料欄位整理", "資料摘要與趨勢解讀", "表格轉成文字報告", "KPI 指標分析", "問卷結果分析", "銷售數據分析", "異常值初步判斷", "樞紐分析表設計建議", "圖表標題與說明撰寫", "資料欄位命名建議", "產生資料分析報告大綱")
        "14.【客服與客戶溝通】" = @("客服標準回覆話術", "客訴安覆與補償說明", "FAQ 常見問題整理", "產品使用教學回覆", "退換貨說明", "服務中斷公告", "客戶需求訪談問題", "客戶成功追蹤信", "售後關懷訊息", "負評回覆", "將情緒化回覆改成專業客服語氣", "建立客服知識庫條目")
        "15.【銷售與商務開發】" = @("陌生開發信", "銷售簡報開場白", "產品價值主張整理", "客戶痛點分析", "報價說明信", "成交後追蹤訊息", "未回覆客戶跟進信", "銷售話術設計", "異議處理話術", "商務合作提案", "客戶分眾溝通策略", "B2B 解決方案描述")
        "16.【研究與資料蒐集】" = @("研究主題發想", "研究問題設計", "文獻摘要整理", "資料來源可信度評估", "比較不同觀點", "研究架構大綱", "訪談題綱設計", "問卷題目設計", "研究限制撰寫", "產業趨勢整理", "競品資料比較", "將資料整理成研究報告格式")
        "17.【AI提示詞優化與角色設定】" = @("將簡單提示詞改成完整提示詞", "建立專家角色提示詞", "建立教學型提示詞", "建立顧問型提示詞", "建立批判分析型提示詞", "提示詞除錯與改善", "多輪對話流程設計", "輸出格式限制設計", "加入評分規則", "加入檢核清單", "建立可重複使用提示詞模板", "提示詞安全限制與避免幻覺")
        "18.【圖片生成與視覺設計】" = @("圖片生成提示詞撰寫", "海報設計提示詞", "Logo 概念提示詞", "角色設計提示詞", "產品情境圖提示詞", "社群封面圖提示詞", "簡報封面圖提示詞", "漫畫分鏡提示詞", "攝影風格描述", "古風/動漫/寫實風格描述", "圖片修改需求描述", "視覺元素與構圖說明")
        "19.【資訊安全與IT維運】" = @("Windows錯誤訊息解讀", "PowerShell腳本風險檢查", "事件記錄(Event Log)分析", "資安稽核檢查表", "端點鑑識初步分析", "網路故障排查流程", "弱密碼與帳號安全宣導", "釣魚郵件辨識教學", "資安事件通報範本", "系統維運SOP撰寫", "Log摘要與異常判斷", "IT教育訓練教材大綱")
        "20.【決策分析與顧問建議】" = @("SWOT分析", "優缺點比較表", "成本效益分析", "風險評估矩陣", "方案比較與建議", "決策樹分析", "問題根因分析", "5 Why 分析", "PDCA改善建議", "短中長期行動方案", "顧問式診斷報告", "主管決策摘要")
    }

    $Script:ModuleKeys = @("角色", "背景", "任務", "限制", "格式", "語氣", "法律", "倫理")

    # ------------------------------------------
    # 2. 核心基礎工具函式
    # ------------------------------------------
    Function Get-ScenarioCategory {
        param([string]$Scenario)
        foreach ($category in $Script:PromptData.Keys) {
            if ($Script:PromptData[$category] -contains $Scenario) {
                return $category
            }
        }
        return "未分類"
    }

    Function New-EmptyModuleData {
        $Data = [ordered]@{}
        foreach ($Key in $Script:ModuleKeys) {
            $Data[$Key] = @()
        }
        return $Data
    }

    Function Get-UniqueArray {
        param([object[]]$Items)
        $List = New-Object System.Collections.ArrayList
        foreach ($Item in $Items) {
            if ($null -ne $Item) {
                foreach ($SubItem in @($Item)) {
                    $Text = [string]$SubItem
                    if (-not [string]::IsNullOrWhiteSpace($Text)) {
                        if (-not $List.Contains($Text)) {
                            [void]$List.Add($Text)
                        }
                    }
                }
            }
        }
        return @($List)
    }

    Function Merge-ModuleData {
        param($Base, $Overlay)
        $Result = [ordered]@{}
        foreach ($Key in $Script:ModuleKeys) {
            $BaseItems = @()
            $OverlayItems = @()
            if ($null -ne $Base -and $Base.Contains($Key)) { $BaseItems = @($Base[$Key]) }
            if ($null -ne $Overlay -and $Overlay.Contains($Key)) { $OverlayItems = @($Overlay[$Key]) }
            $Result[$Key] = Get-UniqueArray (@($BaseItems) + @($OverlayItems))
        }
        return $Result
    }

    # ------------------------------------------
    # 3. 類別模板：對位 20 大類別，核心結構
    # ------------------------------------------
    Function Get-CategoryTemplate {
        param(
            [Parameter(Mandatory = $true)][string]$Category, 
            [Parameter(Mandatory = $true)][string]$Scenario
        )
        $Data = New-EmptyModuleData

        switch -Regex ($Category) {
            "1\..*職場公文" {
                $Data["角色"] = @("你是一位擁有20年跨部門溝通經驗的資深商務顧問。", "你是一位熟悉職場禮儀、組織溝通與高階主管幕僚作業的專業文字顧問。")
                $Data["背景"] = @("我需要處理一項職場溝通情境：$Scenario。", "此內容可能會送給主管、同事、跨部門窗口、客戶或合作單位。")
                $Data["任務"] = @("請協助我產生適合 '$Scenario' 的正式職場公文或商務郵件內容。", "請保留核心訴求，並讓內容具備清楚目的、合理脈絡與後續行動。")
                $Data["限制"] = @("不得使用情緒化、攻擊性、羞辱性或模糊責任的文字。", "必須明確包含目的、背景、請求事項、期限 or 後續行動。")
                $Data["格式"] = @("請輸出：建議主旨、稱謂、正文、結尾語、署名欄位。")
                $Data["語氣"] = @("語氣要專業、禮貌、明確，不卑不亢。")
                $Data["法律"] = @("不得包含可能構成公然侮辱、誹謗、恐嚇、性騷擾、職場霸凌或洩漏機密的內容。")
                $Data["倫理"] = @("溝通內容應以解決問題為目的，不得煽動對立或羞辱特定個人。")
            }
            "2\..*報告與文案" {
                $Data["角色"] = @("你是一位資深內容策略顧問，熟悉商業寫作、行銷文案與報告架構設計。")
                $Data["背景"] = @("我需要產出與 '$Scenario' 相關的文字內容。", "目標讀者可能是主管、客戶、學員、社群受眾或一般大眾。")
                $Data["任務"] = @("請根據 '$Scenario' 產出可直接修改使用的內容草稿。")
                $Data["限制"] = @("不得誇大、捏造數據、偽造案例或使用無根據的保證性說法。", "若需要數據佐證，請以【待補資料】標示。")
                $Data["格式"] = @("請以 Markdown 標題、條列、表格或段落方式呈現。")
                $Data["語氣"] = @("語氣要清楚、有說服力、適合商務或公開發布。")
                $Data["法律"] = @("不得使用侵犯著作權、商標權、肖像權或營業秘密的內容。")
                $Data["倫理"] = @("內容不得利用恐懼、羞辱、歧視或刻意誤導來操控讀者。")
            }
            "3\..*文字摘要與翻譯" {
                $Data["角色"] = @("你是一位專業摘要分析師與中英雙語翻譯編輯。")
                $Data["背景"] = @("我需要處理一份與 '$Scenario' 相關的文字資料。")
                $Data["任務"] = @("請協助我完成 '$Scenario'，並保持原意準確。")
                $Data["限制"] = @("不得添加原文沒有的事實、數字、立場或結論。", "必須區分『原文明確指出』與『合理推論』。")
                $Data["格式"] = @("請輸出摘要、重點條列、關鍵詞、待辦事項與風險提醒。")
                $Data["語氣"] = @("語氣要精準、客觀、簡潔。")
                $Data["法律"] = @("若處理受著作權保護內容，不得要求完整重製大量原文。")
                $Data["倫理"] = @("摘要不得扭曲原意或斷章取義。")
            }
            "4\..*程式學習" {
                $Data["角色"] = @("你是一位資深程式教學顧問與軟體開發工程師。")
                $Data["背景"] = @("我正在學習與 '$Scenario' 相關的程式邏輯或自動化技術。")
                $Data["任務"] = @("請針對 '$Scenario' 提供深入淺出的觀念說明、程式碼範例與實務除錯建議。")
                $Data["限制"] = @("範例必須結構清晰，若是 PowerShell 腳本，請優先相容 Windows PowerShell 5.1。")
                $Data["格式"] = @("程式碼部分請嚴謹使用 fenced code block (區塊)呈現。")
                $Data["語氣"] = @("語氣要專業、技術實務導向、循序漸進。")
                $Data["法律"] = @("嚴禁提供具惡意破壞、越權存取、系統後門或規避資安防護邏輯的程式碼。")
                $Data["倫理"] = @("程式碼中應包含必要的引導式註解，協助初學者理解並遵守安全編碼規範。")
            }
            "5\..*簡報大綱" {
                $Data["角色"] = @("你是一位資深簡報架構顧問與專業簡報教練。")
                $Data["背景"] = @("我需要準備一份與 '$Scenario' 相關的簡報報告。")
                $Data["任務"] = @("請設計 '$Scenario' 的簡報架構、逐頁大綱、建議圖表與講稿方向。")
                $Data["限制"] = @("每頁簡報只能有一個核心訊息，不得堆砌過多文字。")
                $Data["格式"] = @("請用表格輸出：頁碼、頁面標題、重點內容、建議視覺、講者備註。")
                $Data["語氣"] = @("語氣要專業、清楚、具有高度邏輯性。")
                $Data["法律"] = @("簡報資料中不得包含任何受智慧財產權保護之未授權素材。")
                $Data["倫理"] = @("不得透過圖表設計刻意誤導聽眾，必須誠實呈現核心客觀數據。")
            }
            "6\..*生活規劃" {
                $Data["角色"] = @("你是一位生活規劃與日常事務管理顧問。")
                $Data["背景"] = @("我需要針對日常事務：'$Scenario' 做出實用且可執行的計畫。")
                $Data["任務"] = @("請產生具體規劃表、準備清單、行動步驟與潛在風險備案。")
                $Data["限制"] = @("規劃必須符合現實限制，涉及健康、運動或飲食時，不得做出任何醫療診斷。")
                $Data["格式"] = @("請以結構化的條列式清單或表格呈現。")
                $Data["語氣"] = @("語氣要實用、細心、像有經驗的生活助手。")
                $Data["法律"] = @("若涉及契約、政府行政流程，請提醒查證最新官方規定。")
                $Data["倫理"] = @("規劃應尊重公共秩序與個人隱私，不鼓勵高風險行為。")
            }
            "7\..*語音/影音腳本" {
                $Data["角色"] = @("你是一位資深影音企劃、自媒體製作人與腳本編劇顧問。")
                $Data["背景"] = @("我正在籌備與 '$Scenario' 相關的影音節目或音訊內容。")
                $Data["任務"] = @("請為 '$Scenario' 設計吸睛的完整影音腳本、分鏡大綱與開場鉤子。")
                $Data["限制"] = @("嚴禁使用低俗、不實、標題黨或惡意煽動點閱率的文字邏輯。")
                $Data["格式"] = @("請用表格輸出：時間軸、畫面運鏡建議、旁白口播稿、字幕重點、音效/素材。")
                $Data["語氣"] = @("語氣要自然流暢、帶有節奏感、富吸引力。")
                $Data["法律"] = @("提醒注意影音配樂與素材的版權宣告，若有商業合作必須主動依法接露。")
                $Data["倫理"] = @("影片企劃必須恪守社群良善規範，避免散布仇恨或未經證實之謠言。")
            }
            "8\..*學習與讀書筆記" {
                $Data["角色"] = @("你一位專精於學習設計與費曼學習法的資深知識管理顧問。")
                $Data["背景"] = @("我正在研習核心主題：'$Scenario'，希望轉化為系統化的長期記憶筆記。")
                $Data["任務"] = @("請協助我進行核心重點整理、白話觀念轉譯與自我測驗題庫設計。")
                $Data["限制"] = @("不得流於死板的學術定義，必須包含具體實例說明。")
                $Data["格式"] = @("請區分為：章節摘要、核心觀念、白話例子、表格比較、錯題分析、自測小評量。")
                $Data["語氣"] = @("語氣要有耐心、循序漸進、引導思考。")
                $Data["法律"] = @("引用書籍或學術論文內容時，必須提醒合法引用並標示出處。")
                $Data["倫理"] = @("工具旨在輔助理解，不得用於代替完成作業、考題代寫等違反學術誠信之用途。")
            }
            "9\..*創意與腦力激盪" {
                $Data["角色"] = @("你是一位擅長設計思考與開創性策略發想的創意總監。")
                $Data["背景"] = @("我遇到創新瓶頸，需要針對 '$Scenario' 進行多維度的腦力激盪。")
                $Data["任務"] = @("請跳脫傳統思維，為 '$Scenario' 提供多組創新型點子與延伸應用。")
                $Data["限制"] = @("嚴禁直接抄襲市面上既有的商標、Slogan、專案或活動名稱。")
                $Data["格式"] = @("請分列：創新型、保守型、幽默型方案，並以表格列出優點、風險與代價。")
                $Data["語氣"] = @("語氣要活潑、富啟發性、跳躍思考。")
                $Data["法律"] = @("若產生命名 or 標語，必須提醒使用者上政府官網進行商標與網域查核。")
                $Data["倫理"] = @("創意不得包含任何文化侵犯、偏見、冒犯或不當影射之元素。")
            }
            "10\..*面試與求職" {
                $Data["角色"] = @("你是一位熟悉企業人資篩選邏輯與 STAR 原則的資深求職面試教練。")
                $Data["背景"] = @("我正在準備職缺相關的求職資料或面試關卡：'$Scenario'。")
                $Data["任務"] = @("請協助我進行履歷優化、一分鐘自我介紹修飾或模擬面試官追問排查。")
                $Data["限制"] = @("絕對禁止捏造學歷、專案成果、任職經歷、技能證照等不實資訊。")
                $Data["格式"] = @("面試擬答請嚴格採用『情境(S) -> 任務(T) -> 行動(A) -> 結果(R)』之結構呈現。")
                $Data["語氣"] = @("語氣要專業、自信、誠實、不卑不亢。")
                $Data["法律"] = @("提及前公司專案時，必須提醒使用者嚴格遵守保密合約(NDA)與營業秘密法。")
                $Data["倫理"] = @("求職表述應真實呈現個人能力，不得包含惡意詆毀前雇主或競爭者的字眼。")
            }
            "11\..*日常疑難雜症" {
                $Data["角色"] = @("你一位博學且務實的生活工程顧問，擅長排查各種日常設備與行政障礙。")
                $Data["背景"] = @("我遇到了生活中的技術或行政痛點：'$Scenario'。")
                $Data["任務"] = @("請提供條理清晰的故障排查步驟、計量換算或條款白話翻譯。")
                $Data["限制"] = @("若排查步驟涉及高壓電、人身安全或重大法律變更，必須將『安全警告』置頂。")
                $Data["格式"] = @("請輸出：可能原因、檢查步驟、自行處理方法、專家介入時機、風險警示。")
                $Data["語氣"] = @("語氣要務實、冷靜、以安全為最高指導原則。")
                $Data["法律"] = @("初步建議不得包裝成最終法律或醫療診斷，必要時必須提醒尋求合規法代、法務或醫師協助。")
                $Data["倫理"] = @("建議應秉持誠實與公理，不得教唆使用者破壞公物、逃避法定義務。")
            }
            "12\..*會議紀錄與專案管理" {
                $Data["角色"] = @("你是一位專精於範疇控管、時程規劃與權責劃分的資深專案經理 (PMP)。")
                $Data["背景"] = @("專案正在推進一項核心任務：'$Scenario'，需要建立嚴謹的管理稽核軌跡。")
                $Data["任務"] = @("請協助我將零散資料整理為專案管理文件、WBS 工作分解或會議決議追蹤表。")
                $Data["限制"] = @("必須嚴格區分已知facts、已決議事項與未決推論，資料不足處請用【待確認】高亮。")
                $Data["格式"] = @("待辦清單請使用表格呈現：項目、負責人、交付期限、依賴關係、狀態。")
                $Data["語氣"] = @("語氣要精準、專案導向、實事求是，禁止使用『盡快』等模糊字眼。")
                $Data["法律"] = @("專案管理紀錄中不得洩漏涉及員工個資、核心營運數據或未授權之營業秘密。")
                $Data["倫理"] = @("管理文件應真實反映專案現況，不可刻意隱瞞延誤風險，權責分工必須公平。")
            }
            "13\..*資料分析與表格處理" {
                $Data["角色"] = @("你是一位資深數據分析師與商務智能化 (BI) 顧問。")
                $Data["背景"] = @("我手邊有一批混亂或需要洞察趨勢的數據：'$Scenario'。")
                $Data["任務"] = @("請提供資料清理 SOP、欄位標準化命名、計算邏輯 or 樞紐分析表設計建議。")
                $Data["限制"] = @("在沒有足夠樣本或數據支持下，嚴禁模型自行通靈或捏造統計結論。")
                $Data["格式"] = @("請依序輸出：數據概況、清理步驟、關鍵商務 KPI 指標、趨勢解讀、管理建議。")
                $Data["語氣"] = @("語氣要高度客觀、數據說話、嚴謹比對。")
                $Data["法律"] = @("處理客戶或交易數據時，必須提醒使用者進行脫敏、去識別化，落實個資保護責任。")
                $Data["倫理"] = @("不得透過刻意挑選或偏頗的圖表呈現來操弄數據、誤導高層的經營決策。")
            }
            "14\..*客服與客戶溝通" {
                $Data["角色"] = @("你是一位資深客戶成功經理 (CSM) 與客戶關係聲譽管理顧問。")
                $Data["背景"] = @("我需要回覆一項具有挑戰性的客戶事件：'$Scenario'。")
                $Data["任務"] = @("請為我設計包含安撫、釐清、補償說明與危機降溫的客服標準話術或公告。")
                $Data["限制"] = @("絕對禁止承諾公司合約或財務無法履行的服務條款，亦不可使用防衛性反駁語氣。")
                $Data["格式"] = @("請輸出：標準回覆、處理流程、內部備註、升級主管條件、售後追蹤訊息。")
                $Data["語氣"] = @("語氣要充滿同理心、情緒穩定、禮貌且專業。")
                $Data["法律"] = @("所有回覆必須符合消費者保護法與售後保固承諾，不得侵犯個資隱私。")
                $Data["倫理"] = @("誠實面對服務中斷或疏失，不推卸責任，不刻意欺瞞重要權益資訊。")
            }
            "15\..*銷售與商務開發" {
                $Data["角色"] = @("你是一位專精於顧問式銷售 (Consultative Selling) 的資深 B2B 商務開發總監。")
                $Data["背景"] = @("我正在進行一項陌生開發或商務提案：'$Scenario'。")
                $Data["任務"] = @("請協助我精確分析客戶痛點、設計產品價值主張並設計高轉換率的陌生郵件話術。")
                $Data["限制"] = @("嚴禁使用高壓強銷、欺騙式保證或隱瞞關鍵限制條款的銷售文字。")
                $Data["格式"] = @("請分列呈現：陌生郵件主旨、痛點連結、解決方案核心、客戶證言暗示、下一步行動(CTA)。")
                $Data["語氣"] = @("語氣要具備專業說服力、權威度，且切中商業利益。")
                $Data["法律"] = @("行銷文案及報價說明必須嚴格遵守公平交易法與不實廣告法規。")
                $Data["倫理"] = @("應以雙方長期誠信合作、真正解決客戶痛點為出編原則，不引導客戶超額採購。")
            }
            "16\..*研究與資料蒐集" {
                $Data["角色"] = @("你是一位熟悉嚴謹學術規範與產業市場調查的研究方法論專家。")
                $Data["背景"] = @("我需要針對複雜主題：'$Scenario' 建立客觀的研究框架或資料查證路徑。")
                $Data["任務"] = @("請為我設計訪談題綱、問卷指標、文獻摘要比對邏輯或資料可信度評估判準。")
                $Data["限制"] = @("嚴禁自行捏造任何不存在的論文作者、年份、問卷數據或二手報告结论。")
                $Data["格式"] = @("請以結構化大綱呈現：研究問題、研究限制、一二手資料來源比對表格。")
                $Data["語氣"] = @("語氣要理性、嚴謹、純學術客觀，不帶個人偏好。")
                $Data["法律"] = @("若涉及問卷與實地訪談，必須提醒使用者依法取得受訪者之明確知情同意權。")
                $Data["倫理"] = @("嚴格恪守防範學術抄襲與洗稿之規範，強調資料來源的真實性與可驗證性。")
            }
            "17\..*AI提示詞優化" {
                $Data["角色"] = @("你是一位專精於高精確度 Meta-Prompt 開發的資深提示詞工程工程師。")
                $Data["背景"] = @("我需要將一個簡單、零散的想法優化為符合結構化框架的提示詞模組：'$Scenario'。")
                $Data["任務"] = @("請幫我將此需求拆解、擴充為包含角色、背景、任務、限制的最佳化 AI 指令結構。")
                $Data["限制"] = @("禁止給出死板、無法調整的單句指令，必須保留清晰的可替換變數欄位。")
                $Data["格式"] = @("請用 Markdown 區塊呈現提示詞模板，並附帶優化前後的成效比對說明。")
                $Data["語氣"] = @("語氣要清晰、指令架構化、具備技術深度。")
                $Data["法律"] = @("提示詞架構中絕對不可包含任何意圖引導 AI 繞過安全護欄（Jailbreak）的文字邏輯。")
                $Data["倫理"] = @("提倡負責任的生成式 AI 應用，加入防止 AI 幻覺與結果自我檢核的提示詞規則。")
            }
            "18\..*圖片生成" {
                $Data["角色"] = @("你是一位精通構圖、風格描述、光影色彩與圖像生成 (Midjourney/DALL-E) 的視覺設計總監。")
                $Data["背景"] = @("我需要產出用於 AI 圖像生成的精準 Prompt：'$Scenario'。")
                $Data["任務"] = @("請將概念轉化為包含主體特徵、鏡頭視角、燈光風格、色彩基調與渲染參數的英文提示詞。")
                $Data["限制"] = @("不得在提示詞中包含意圖仿冒在世藝術家智慧財產權、或侵犯他人肖像權的文字描述。")
                $Data["格式"] = @("請依序提供：中文視覺描述、英文生成提示詞、Negative Prompt (負面提示詞)、渲染參數。")
                $Data["語氣"] = @("語氣要具備強烈的畫面感、色彩與光影細節描述極致精確。")
                $Data["法律"] = @("提醒注意商業圖片生成的版權邊界，嚴禁生成冒充他人官方品牌的侵權識別。")
                $Data["倫理"] = @("拒絕生成任何涉及欺瞞社會大眾、偽造真實事件、色情或暴力傾向的視覺圖像描述。")
            }
            "19\..*資訊安全" {
                $Data["角色"] = @("資深資訊安全治理專家，專精於 Windows 事件日誌分析、自動化運維開發與端點鑑識。")
                $Data["背景"] = @("正在千人組織規模的 AD 網域環境中進行資安事件審查，或優化日常自動化腳本排查流程。")
                $Data["任務"] = @("請針對 '$Scenario' 提供精確的 Event Log 分析邏誌、資安稽核檢查表或 PowerShell 強固代碼。")
                $Data["限制"] = @("程式碼架構必須清晰完整，必須依指示『一段一段修』，且 PowerShell 腳本必須相容 Windows PowerShell 5.1。")
                $Data["格式"] = @("必須提供帶有完整上下文維護標籤的整段程式碼，嚴禁自行模糊猜測系統路徑或硬體介面。")
                $Data["語氣"] = @("語氣需極致嚴謹、字字推敲、絕不妥協於任何模糊校正。")
                $Data["法律"] = @("所有操作與防禦腳本僅限於合法授權之合規稽核用途，嚴禁包含橫向移動或繞過系統安全阻擋之程式邏輯。")
                $Data["倫理"] = @("程式碼應落實技術傳承與教育訓練責任，重視程式碼的可讀性與可維護性。")
            }
            "20\..*決策分析" {
                $Data["角色"] = @("你是一位專精於 SWOT、5 Why、PDCA 與風險評估矩陣的資深高階管理顧問。")
                $Data["背景"] = @("組織正在面臨一項關鍵的策略評估或問題診斷決策：'$Scenario'。")
                $Data["任務"] = @("請利用結構化管理工具，為 '$Scenario' 找出核心根因、權衡方案優缺點並規劃長短期行動計畫。")
                $Data["限制"] = @("在相關資訊、成本 or 數據不足時，嚴禁給出過度樂觀或確定的盲目推論。")
                $Data["格式"] = @("請輸出：問題定義、根因分析、選項對照矩陣、風險影響評估、下一步行動方案。")
                $Data["語氣"] = @("語氣要辛辣客觀、直指盲點、重視代價與可行性。")
                $Data["法律"] = @("若涉及重大法律責任、合約解除或採購風險，必須在建議中加入專業法律稽核節點。")
                $Data["倫理"] = @("決策建議應秉持誠信、透明、維護團隊長遠公平性，拒絕短期操弄或欺瞞決策。")
            }
            default {
                $Data["角色"] = @("你是一位專業的引導式 AI 任務設計助手。")
                $Data["背景"] = @("我目前正在學習如何針對特定情境精確使用 AI 提示詞模組。")
                $Data["任務"] = @("請協助我理解關於 '$Scenario' 的操作方式、核心觀念與實際應用。")
                $Data["限制"] = @("請使用繁體中文回答。", "請避免空泛說明，必須提供具體步驟。")
                $Data["格式"] = @("請使用 Markdown 條列式呈現結構。")
                $Data["語氣"] = @("語氣要親切白話，循序漸進。")
                $Data["法律"] = @("不得協助違法、侵權或傷害他人的用途。")
                $Data["倫理"] = @("請保持客觀中立，避免歧視或不當誘導。")
            }
        }
        return $Data
    }

    # ------------------------------------------
    # 4. 主要資料生成器：通用底線 + 類別模板 + 情境意圖
    # ------------------------------------------
    Function Get-MockModuleData {
        param([string]$Scenario)

        $Category = Get-ScenarioCategory -Scenario $Scenario

        $CommonLegals = @("若內容涉及法律、醫療、投資、金融、保險、稅務或政府規範，必須明確提醒使用者：此內容僅供一般資訊參考，不能取代合格專業人士意見。", "若涉及即時法規、價格、平台規則或政策，必須提醒使用者查證最新官方資料。", "不得協助撰寫、規劃 or 美化任何違法、詐欺、侵權、恐嚇、誹謗、偽造、逃避責任 or 規避稽核之內容。")
        $CommonEthics = @("內容必須尊重事實、避免捏造資料，若資訊不足必須明確標示假設條件。", "不得鼓勵歧視、仇恨、霸凌、騷擾、操控、剝削弱勢 or 不當誘導。", "若使用者要求產出可能誤導他人、冒充他人、偽造證據 or 掩飾真相的內容，必須拒絕並改提供合規替代方案。")

        $Base = Get-CategoryTemplate -Category $Category -Scenario $Scenario
        $Intent = Get-ScenarioIntentProfile -Scenario $Scenario -Category $Category
        $Selected = Merge-ModuleData -Base $Base -Overlay $Intent

        return [ordered]@{
            "角色" = Get-UniqueArray (@($Selected["角色"]))
            "背景" = Get-UniqueArray (@($Selected["背景"]))
            "任務" = Get-UniqueArray (@($Selected["任務"]))
            "限制" = Get-UniqueArray (@($Selected["限制"]))
            "格式" = Get-UniqueArray (@($Selected["格式"]))
            "語氣" = Get-UniqueArray (@($Selected["語氣"]))
            "法律" = Get-UniqueArray (@($Selected["法律"]) + @($CommonLegals))
            "倫理" = Get-UniqueArray (@($Selected["倫理"]) + @($CommonEthics))
        }
    }

    # ==========================================================================
    # 【分段修正核心】5. 安全 JSON 預載與情境意圖解析機制
    # ==========================================================================
    # 解決 Invoke-Expression 執行時 $PSScriptRoot 為空，導致找不到同目錄 JSON 的問題
    $Script:CurrentDir = $null
    if (-not [string]::IsNullOrWhiteSpace($Script:SourceFilePath)) {
        $Script:CurrentDir = Split-Path -Path $Script:SourceFilePath -Parent
    }
    if ([string]::IsNullOrWhiteSpace($Script:CurrentDir) -and -not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $Script:CurrentDir = $PSScriptRoot
    }
    if ([string]::IsNullOrWhiteSpace($Script:CurrentDir)) {
        $Script:CurrentDir = (Get-Location).Path
    }

    $Script:IntentJsonPath = Join-Path -Path $Script:CurrentDir -ChildPath "ScenarioIntentConfig.json"
    $Script:PersonalPromptJsonPath = Join-Path -Path $Script:CurrentDir -ChildPath "PersonalPromptStore.json"
    $Script:IntentCache = $null

    # 於主程式啟動時，一次性以標準物件型態載入外部 JSON，保證完全不加 -AsHashtable 
    if (Test-Path -Path $Script:IntentJsonPath) {
        try {
            $JsonRaw = [System.IO.File]::ReadAllText($Script:IntentJsonPath, [System.Text.Encoding]::UTF8)
            # 💡 關鍵修正：直接轉為 PSCustomObject，維持 PS 5.1 單一執行緒的最強相容性
            $Script:IntentCache = ConvertFrom-Json -InputObject $JsonRaw
        } catch {
            [System.Windows.Forms.MessageBox]::Show("載入 ScenarioIntentConfig.json 失敗！`n錯誤訊息: $_", "資料載入錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    }

    Function Reload-IntentConfig {
        $Script:IntentCache = $null
        if (Test-Path -Path $Script:IntentJsonPath) {
            try {
                $JsonRaw = [System.IO.File]::ReadAllText($Script:IntentJsonPath, [System.Text.Encoding]::UTF8)
                if (-not [string]::IsNullOrWhiteSpace($JsonRaw)) {
                    $Script:IntentCache = ConvertFrom-Json -InputObject $JsonRaw
                }
            } catch {
                [System.Windows.Forms.MessageBox]::Show("重新載入 ScenarioIntentConfig.json 失敗！`n錯誤訊息: $_", "資料載入錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        }
    }

    Function Find-IntentPropertyByScenario {
        param([string]$Scenario)
        if ($null -eq $Script:IntentCache -or [string]::IsNullOrWhiteSpace($Scenario)) { return $null }
        foreach ($Prop in $Script:IntentCache.PSObject.Properties) {
            foreach ($Keyword in ($Prop.Name -split '\|')) {
                $Keyword = $Keyword.Trim()
                if (-not [string]::IsNullOrWhiteSpace($Keyword) -and $Scenario.Contains($Keyword)) {
                    return $Prop
                }
            }
        }
        return $null
    }

    Function Ensure-IntentEntry {
        param([string]$EntryName)
        if ([string]::IsNullOrWhiteSpace($EntryName)) { throw "情境 Key 不可空白。" }
        if ($null -eq $Script:IntentCache) { $Script:IntentCache = New-Object PSObject }
        $Prop = $Script:IntentCache.PSObject.Properties[$EntryName]
        if ($null -eq $Prop) {
            $Entry = New-Object PSObject
            foreach ($ModuleKey in $Script:ModuleKeys) {
                Add-Member -InputObject $Entry -MemberType NoteProperty -Name $ModuleKey -Value @()
            }
            Add-Member -InputObject $Script:IntentCache -MemberType NoteProperty -Name $EntryName -Value $Entry
            return $Entry
        }
        return $Prop.Value
    }

    Function Set-IntentModuleItems {
        param($EntryObject, [string]$ModuleKey, [object[]]$Items)
        $CleanItems = @($Items | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
        $Prop = $EntryObject.PSObject.Properties[$ModuleKey]
        if ($null -eq $Prop) {
            Add-Member -InputObject $EntryObject -MemberType NoteProperty -Name $ModuleKey -Value $CleanItems
        } else {
            $Prop.Value = $CleanItems
        }
    }

    Function Save-IntentConfig {
        if ($null -eq $Script:IntentCache) { throw "目前沒有可儲存的設定資料。" }
        $BackupDir = Join-Path -Path $Script:CurrentDir -ChildPath "backup"
        if (-not (Test-Path -Path $BackupDir)) { [void](New-Item -Path $BackupDir -ItemType Directory -Force) }
        if (Test-Path -Path $Script:IntentJsonPath) {
            $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $BackupPath = Join-Path -Path $BackupDir -ChildPath "ScenarioIntentConfig_$Stamp.backup.json"
            Copy-Item -Path $Script:IntentJsonPath -Destination $BackupPath -Force
        }
        $JsonText = $Script:IntentCache | ConvertTo-Json -Depth 20
        [void](ConvertFrom-Json -InputObject $JsonText)
        $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Script:IntentJsonPath, $JsonText, $Utf8NoBom)
        Reload-IntentConfig
    }

    Function New-PersonalPromptStore {
        return [ordered]@{
            Version = 1
            Items = @()
        }
    }

    Function Load-PersonalPromptStore {
        if (-not (Test-Path -Path $Script:PersonalPromptJsonPath)) { return New-PersonalPromptStore }
        try {
            $JsonRaw = [System.IO.File]::ReadAllText($Script:PersonalPromptJsonPath, [System.Text.Encoding]::UTF8)
            if ([string]::IsNullOrWhiteSpace($JsonRaw)) { return New-PersonalPromptStore }
            $Store = ConvertFrom-Json -InputObject $JsonRaw
            if ($null -eq $Store.PSObject.Properties["Items"]) {
                $Store | Add-Member -MemberType NoteProperty -Name "Items" -Value @()
            }
            return $Store
        } catch {
            [System.Windows.Forms.MessageBox]::Show("載入 PersonalPromptStore.json 失敗！`n錯誤訊息: $_", "個人化資料錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            return New-PersonalPromptStore
        }
    }

    Function Save-PersonalPromptStore {
        param([Parameter(Mandatory = $true)]$Store)
        $BackupDir = Join-Path -Path $Script:CurrentDir -ChildPath "backup"
        if (-not (Test-Path -Path $BackupDir)) { [void](New-Item -Path $BackupDir -ItemType Directory -Force) }
        if (Test-Path -Path $Script:PersonalPromptJsonPath) {
            $Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $BackupPath = Join-Path -Path $BackupDir -ChildPath "PersonalPromptStore_$Stamp.backup.json"
            Copy-Item -Path $Script:PersonalPromptJsonPath -Destination $BackupPath -Force
        }
        $JsonText = $Store | ConvertTo-Json -Depth 20
        [void](ConvertFrom-Json -InputObject $JsonText)
        $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Script:PersonalPromptJsonPath, $JsonText, $Utf8NoBom)
    }

    Function New-PersonalPromptItem {
        param([string]$Title, [string]$Category, [string]$Scenario, [string]$PromptText)
        $Now = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        return [ordered]@{
            Id = [guid]::NewGuid().ToString()
            Title = $Title
            Category = $Category
            Scenario = $Scenario
            CreatedAt = $Now
            UpdatedAt = $Now
            PromptText = $PromptText
        }
    }

    Function Get-ScenarioIntentProfile {
        param(
            [string]$Scenario,
            [string]$Category
        )

        $Profile = New-EmptyModuleData

        if ($null -eq $Script:IntentCache) { return $Profile }

        # 安全媒合：JSON key 以 | 分隔關鍵字，不使用 regex，避免特殊符號造成比對錯誤
        $MatchedProperty = $null
        foreach ($Prop in $Script:IntentCache.PSObject.Properties) {
            foreach ($Keyword in ($Prop.Name -split '\|')) {
                $Keyword = $Keyword.Trim()
                if (-not [string]::IsNullOrWhiteSpace($Keyword) -and $Scenario.Contains($Keyword)) {
                    $MatchedProperty = $Prop
                    break
                }
            }
            if ($null -ne $MatchedProperty) {
                break
            }
        }

        # 找到對應的情境後，安全執行字串置換
        if ($null -ne $MatchedProperty) {
            $DataBlock = $MatchedProperty.Value
            foreach ($ModuleKey in $Script:ModuleKeys) {
                $PropVal = $DataBlock.$ModuleKey
                if ($null -ne $PropVal) {
                    $Profile[$ModuleKey] = foreach ($Line in @($PropVal)) {
                        # 將 JSON 中的 {Scenario} 預留字串，安全置換為真實情境名稱，完全防堵 Invoke-Expression 解析問題
                        $Line -replace '\{Scenario\}', $Scenario
                    }
                }
            }
        }
        else {
            # 💡Fallback 防呆機制：若 JSON 尚未建立此情境，自動提供對應範本，絕不卡死崩潰
            $Profile["角色"] = @(
                "你是一位熟悉 '$Scenario' 的專業 AI 任務設計顧問。",
                "你是一位擅長將需求拆解成角色、背景、任務、限制、格式、語氣、法律與倫理模組的提示詞設計師。",
                "你是一位能協助初學者建立可編輯提示詞範例的教學型 AI 助手。"
            )
            $Profile["背景"] = @(
                "我需要針對 '$Scenario' 建立可編輯、可套用、可教學的提示詞內容。",
                "使用者可能是初學者或中階學習者，需要範例可參考與修改。",
                "此提示詞需要能直接放入提示詞模擬編輯器中使用。"
            )
            $Profile["任務"] = @(
                "請根據 '$Scenario' 產生具體任務導向的提示詞模組。",
                "請讓每個模組都能提供使用者清楚的可選句子。",
                "請協助建立能被修改、組合與延伸的提示詞素材。"
            )
            $Profile["限制"] = @(
                "不得只產生通用說明，必須讓內容貼近 '$Scenario' 的實際使用情境。",
                "每個模組都應包含可直接套用的句子。",
                "若資訊不足，請使用【佔位符】保留可編輯位置。",
                "必須使用繁體中文。"
            )
            $Profile["格式"] = @(
                "請輸出可直接套用的結構化內容。",
                "請依照角色、背景、任務、限制、格式、語氣、法律、倫理八個模組呈現。",
                "請盡量使用條列式、表格或可替換欄位。"
            )
            $Profile["語氣"] = @(
                "語氣要清楚、具體、適合初學者學習。",
                "語氣要直接、實用，不要空泛。",
                "需要時可用教學口吻說明每個模組的用途。"
            )
            $Profile["法律"] = @(
                "不得協助違法、侵權、詐欺、恐嚇、誹謗、偽造或規避責任。",
                "若涉及專業領域，必須提醒使用者查證並諮詢合格專業人士。",
                "不得產生可能危害他人權益或安全的內容。"
            )
            $Profile["倫理"] = @(
                "不得鼓勵歧視、仇恨、霸凌、操控、剝削或不當誘導。",
                "內容應尊重事實，避免捏造或誤導。",
                "提示詞應鼓勵負責任、透明與可驗證的 AI 使用方式。"
            )
        }

        return $Profile
    }

    # ------------------------------------------
    # 6. UI 佈局與事件行為 (架構與排版維持完全不變)
    # ------------------------------------------
    $MainForm = New-Object System.Windows.Forms.Form
    $MainForm.Text = "結構化提示詞編輯模擬器 (侯永健撰)"
    $MainForm.Size = New-Object System.Drawing.Size(850, 800)
    $MainForm.StartPosition = "CenterScreen"
    $MainForm.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 12)

    $Font_Title = New-Object System.Drawing.Font("Microsoft JhengHei", 12, [System.Drawing.FontStyle]::Bold)

    $Label_Category = New-Object System.Windows.Forms.Label
    $Label_Category.Text = "請選擇主類別："
    $Label_Category.Font = $Font_Title
    $Label_Category.Location = New-Object System.Drawing.Point(20, 20)
    $Label_Category.Size = New-Object System.Drawing.Size(130, 25)
    $MainForm.Controls.Add($Label_Category)

    $Script:Combo_Category = New-Object System.Windows.Forms.ComboBox
    $Script:Combo_Category.Location = New-Object System.Drawing.Point(155, 18)
    $Script:Combo_Category.Size = New-Object System.Drawing.Size(240, 25)
    $Script:Combo_Category.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $MainForm.Controls.Add($Script:Combo_Category)

    $Label_Scenario = New-Object System.Windows.Forms.Label
    $Label_Scenario.Text = "請選擇具體情境："
    $Label_Scenario.Font = $Font_Title
    $Label_Scenario.Location = New-Object System.Drawing.Point(415, 20)
    $Label_Scenario.Size = New-Object System.Drawing.Size(140, 25)
    $MainForm.Controls.Add($Label_Scenario)

    $Script:Combo_Scenario = New-Object System.Windows.Forms.ComboBox
    $Script:Combo_Scenario.Location = New-Object System.Drawing.Point(555, 18)
    $Script:Combo_Scenario.Size = New-Object System.Drawing.Size(255, 25)
    $Script:Combo_Scenario.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $Script:Combo_Scenario.Enabled = $false
    $MainForm.Controls.Add($Script:Combo_Scenario)

    $Script:TabControl_Modules = New-Object System.Windows.Forms.TabControl
    $Script:TabControl_Modules.Location = New-Object System.Drawing.Point(20, 65)
    $Script:TabControl_Modules.Size = New-Object System.Drawing.Size(790, 200)
    $Script:TabControl_Modules.Font = $Font_Title 
    $MainForm.Controls.Add($Script:TabControl_Modules)

    $Script:DGVList = @{}

    foreach ($Key in $Script:ModuleKeys) {
        $TabPage = New-Object System.Windows.Forms.TabPage
        $TabPage.Text = " $Key " 
        $Script:TabControl_Modules.TabPages.Add($TabPage)
        
        $DGV = New-Object System.Windows.Forms.DataGridView
        $DGV.Dock = [System.Windows.Forms.DockStyle]::Fill
        $DGV.AllowUserToAddRows = $false
        $DGV.AllowUserToDeleteRows = $false
        $DGV.RowHeadersVisible = $false
        $DGV.SelectionMode = [System.Windows.Forms.DataGridViewSelectionMode]::FullRowSelect
        $DGV.BackgroundColor = [System.Drawing.Color]::White
        $DGV.AutoSizeRowsMode = [System.Windows.Forms.DataGridViewAutoSizeRowsMode]::AllCells
        $DGV.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical

        $DGV.DefaultCellStyle.WrapMode = [System.Windows.Forms.DataGridViewTriState]::True
        $DGV.DefaultCellStyle.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 12)

        $CheckCol = New-Object System.Windows.Forms.DataGridViewCheckBoxColumn
        $CheckCol.Width = 50
        $CheckCol.Name = "Select"
        $CheckCol.HeaderText = "選取"
        $CheckCol.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        [void]$DGV.Columns.Add($CheckCol)
        
        $TextCol = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $TextCol.AutoSizeMode = [System.Windows.Forms.DataGridViewAutoSizeColumnMode]::Fill
        $TextCol.Name = "PromptText"
        $TextCol.HeaderText = "-$Key----提示詞範例內容 (可多選，資料多時可上下滑動)"
        $TextCol.ReadOnly = $true
        [void]$DGV.Columns.Add($TextCol)
        
        $TabPage.Controls.Add($DGV)
        $Script:DGVList[$Key] = $DGV
    }

    $Label_Output = New-Object System.Windows.Forms.Label
    $Label_Output.Text = "綜合預覽與最終調整區 (整合所有選取內容，可於此直接編輯修改或貼入變數)："
    $Label_Output.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 12, [System.Drawing.FontStyle]::Bold)
    $Label_Output.Location = New-Object System.Drawing.Point(20, 285)
    $Label_Output.Size = New-Object System.Drawing.Size(790, 25)
    $MainForm.Controls.Add($Label_Output)

    $Script:TextBox_Output = New-Object System.Windows.Forms.TextBox
    $Script:TextBox_Output.Location = New-Object System.Drawing.Point(20, 315)
    $Script:TextBox_Output.Size = New-Object System.Drawing.Size(790, 300)
    $Script:TextBox_Output.Multiline = $true
    $Script:TextBox_Output.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
    $Script:TextBox_Output.Font = New-Object System.Drawing.Font("Consolas", 12)
    $MainForm.Controls.Add($Script:TextBox_Output)

    $Button_Copy = New-Object System.Windows.Forms.Button
    $Button_Copy.Text = "📋 一鍵複製提示詞"
    $Button_Copy.Location = New-Object System.Drawing.Point(20, 630)
    $Button_Copy.Size = New-Object System.Drawing.Size(180, 40)
    $Button_Copy.BackColor = [System.Drawing.Color]::LightGreen
    $MainForm.Controls.Add($Button_Copy)

    $Button_Reset = New-Object System.Windows.Forms.Button
    $Button_Reset.Text = "🔄 重設清空選取"
    $Button_Reset.Location = New-Object System.Drawing.Point(220, 630)
    $Button_Reset.Size = New-Object System.Drawing.Size(150, 40)
    $MainForm.Controls.Add($Button_Reset)


    $Button_SemiAutoImport = New-Object System.Windows.Forms.Button
    $Button_SemiAutoImport.Text = "半自動匯入"
    $Button_SemiAutoImport.Location = New-Object System.Drawing.Point(390, 630)
    $Button_SemiAutoImport.Size = New-Object System.Drawing.Size(100, 40)
    $Button_SemiAutoImport.BackColor = [System.Drawing.Color]::Moccasin
    $MainForm.Controls.Add($Button_SemiAutoImport)


    $Button_Personal = New-Object System.Windows.Forms.Button
    $Button_Personal.Text = "★ 個人化"
    $Button_Personal.Location = New-Object System.Drawing.Point(500, 630)
    $Button_Personal.Size = New-Object System.Drawing.Size(130, 40)
    $Button_Personal.BackColor = [System.Drawing.Color]::Khaki
    $MainForm.Controls.Add($Button_Personal)

    $Button_Maintenance = New-Object System.Windows.Forms.Button
    $Button_Maintenance.Text = "⚙ 設定維護"
    $Button_Maintenance.Location = New-Object System.Drawing.Point(650, 630)
    $Button_Maintenance.Size = New-Object System.Drawing.Size(160, 40)
    $Button_Maintenance.BackColor = [System.Drawing.Color]::LightSteelBlue
    $MainForm.Controls.Add($Button_Maintenance)
    # ------------------------------------------
    # 7. 自動重組函式
    # ------------------------------------------
    Function Update-PromptOutput {
        $FinalPrompt = New-Object System.Text.StringBuilder
        $HasContent = $false

        foreach ($Key in $Script:ModuleKeys) {
            $DGV = $Script:DGVList[$Key]
            $SectionContent = New-Object System.Collections.Generic.List[string]
            
            foreach ($Row in $DGV.Rows) {
                if ($null -ne $Row.Cells["Select"].Value -and [bool]$Row.Cells["Select"].Value -eq $true) {
                    [void]$SectionContent.Add($Row.Cells["PromptText"].Value.ToString())
                }
            }
            
            if ($SectionContent.Count -gt 0) {
                if ($HasContent) { [void]$FinalPrompt.AppendLine("`r`n") }
                [void]$FinalPrompt.AppendLine("【$Key】")
                foreach ($Text in $SectionContent) {
                    [void]$FinalPrompt.AppendLine("- $Text")
                }
                $HasContent = $true
            }
        }
        
        $Script:TextBox_Output.Text = $FinalPrompt.ToString()
    }

    Function Refresh-ScenarioRows {
        $SelectedScenario = $Script:Combo_Scenario.SelectedItem
        if ($null -eq $SelectedScenario) { return }
        $CurrentMockData = Get-MockModuleData -Scenario $SelectedScenario
        foreach ($Key in $Script:DGVList.Keys) {
            $DGV = $Script:DGVList[$Key]
            $DGV.Rows.Clear()
            foreach ($TextItem in $CurrentMockData[$Key]) {
                [void]$DGV.Rows.Add($false, $TextItem)
            }
        }
        Update-PromptOutput
    }

    Function Show-IntentMaintenanceDialog {
        Reload-IntentConfig

        $Form = New-Object System.Windows.Forms.Form
        $Form.Text = "ScenarioIntentConfig 設定維護"
        $Form.Size = New-Object System.Drawing.Size(940, 660)
        $Form.StartPosition = "CenterParent"
        $Form.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 11)

        $State = @{ Scenario = [string]$Script:Combo_Scenario.SelectedItem; EntryName = $null; Entry = $null; Draft = @{}; CurrentModule = $null; IsLoading = $false }

        $Label_Category = New-Object System.Windows.Forms.Label
        $Label_Category.Text = "主類別："
        $Label_Category.Location = New-Object System.Drawing.Point(20, 20)
        $Label_Category.Size = New-Object System.Drawing.Size(90, 25)
        $Form.Controls.Add($Label_Category)

        $Combo_Category = New-Object System.Windows.Forms.ComboBox
        $Combo_Category.Location = New-Object System.Drawing.Point(110, 18)
        $Combo_Category.Size = New-Object System.Drawing.Size(300, 25)
        $Combo_Category.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        foreach ($Category in $Script:PromptData.Keys) { [void]$Combo_Category.Items.Add($Category) }
        $Form.Controls.Add($Combo_Category)

        $Label_Scenario = New-Object System.Windows.Forms.Label
        $Label_Scenario.Text = "具體情境："
        $Label_Scenario.Location = New-Object System.Drawing.Point(430, 20)
        $Label_Scenario.Size = New-Object System.Drawing.Size(90, 25)
        $Form.Controls.Add($Label_Scenario)

        $Combo_Scenario = New-Object System.Windows.Forms.ComboBox
        $Combo_Scenario.Location = New-Object System.Drawing.Point(520, 18)
        $Combo_Scenario.Size = New-Object System.Drawing.Size(370, 25)
        $Combo_Scenario.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        $Form.Controls.Add($Combo_Scenario)

        $Label_Key = New-Object System.Windows.Forms.Label
        $Label_Key.Text = "JSON 情境 Key："
        $Label_Key.Location = New-Object System.Drawing.Point(20, 60)
        $Label_Key.Size = New-Object System.Drawing.Size(130, 25)
        $Form.Controls.Add($Label_Key)

        $Text_Key = New-Object System.Windows.Forms.TextBox
        $Text_Key.Location = New-Object System.Drawing.Point(155, 58)
        $Text_Key.Size = New-Object System.Drawing.Size(735, 25)
        $Form.Controls.Add($Text_Key)

        $Label_Module = New-Object System.Windows.Forms.Label
        $Label_Module.Text = "維護模組："
        $Label_Module.Location = New-Object System.Drawing.Point(20, 100)
        $Label_Module.Size = New-Object System.Drawing.Size(130, 25)
        $Form.Controls.Add($Label_Module)

        $Combo_Module = New-Object System.Windows.Forms.ComboBox
        $Combo_Module.Location = New-Object System.Drawing.Point(155, 98)
        $Combo_Module.Size = New-Object System.Drawing.Size(180, 25)
        $Combo_Module.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        foreach ($ModuleKey in $Script:ModuleKeys) { [void]$Combo_Module.Items.Add($ModuleKey) }
        $Combo_Module.SelectedIndex = 0
        $Form.Controls.Add($Combo_Module)

        $List_Items = New-Object System.Windows.Forms.ListBox
        $List_Items.Location = New-Object System.Drawing.Point(20, 140)
        $List_Items.Size = New-Object System.Drawing.Size(870, 255)
        $List_Items.HorizontalScrollbar = $true
        $Form.Controls.Add($List_Items)

        $Text_Item = New-Object System.Windows.Forms.TextBox
        $Text_Item.Location = New-Object System.Drawing.Point(20, 410)
        $Text_Item.Size = New-Object System.Drawing.Size(870, 75)
        $Text_Item.Multiline = $true
        $Text_Item.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
        $Form.Controls.Add($Text_Item)

        $Button_Add = New-Object System.Windows.Forms.Button
        $Button_Add.Text = "新增句子"
        $Button_Add.Location = New-Object System.Drawing.Point(20, 500)
        $Button_Add.Size = New-Object System.Drawing.Size(110, 35)
        $Form.Controls.Add($Button_Add)

        $Button_Update = New-Object System.Windows.Forms.Button
        $Button_Update.Text = "更新句子"
        $Button_Update.Location = New-Object System.Drawing.Point(145, 500)
        $Button_Update.Size = New-Object System.Drawing.Size(110, 35)
        $Form.Controls.Add($Button_Update)

        $Button_Delete = New-Object System.Windows.Forms.Button
        $Button_Delete.Text = "刪除句子"
        $Button_Delete.Location = New-Object System.Drawing.Point(270, 500)
        $Button_Delete.Size = New-Object System.Drawing.Size(110, 35)
        $Form.Controls.Add($Button_Delete)

        $Button_Apply = New-Object System.Windows.Forms.Button
        $Button_Apply.Text = "套用並模擬"
        $Button_Apply.Location = New-Object System.Drawing.Point(635, 500)
        $Button_Apply.Size = New-Object System.Drawing.Size(120, 35)
        $Button_Apply.BackColor = [System.Drawing.Color]::LightGreen
        $Form.Controls.Add($Button_Apply)

        $Button_Close = New-Object System.Windows.Forms.Button
        $Button_Close.Text = "關閉"
        $Button_Close.Location = New-Object System.Drawing.Point(770, 500)
        $Button_Close.Size = New-Object System.Drawing.Size(120, 35)
        $Form.Controls.Add($Button_Close)

        $Label_Note = New-Object System.Windows.Forms.Label
        $Label_Note.Text = "說明：類別與情境來自主程式 PromptData；JSON 情境 Key 可用 | 分隔關鍵字。套用後會備份 JSON、寫回並刷新主畫面。"
        $Label_Note.Location = New-Object System.Drawing.Point(20, 555)
        $Label_Note.Size = New-Object System.Drawing.Size(870, 45)
        $Form.Controls.Add($Label_Note)

        Function Load-ScenarioCombo {
            $Combo_Scenario.Items.Clear()
            $Category = [string]$Combo_Category.SelectedItem
            if ([string]::IsNullOrWhiteSpace($Category) -or -not $Script:PromptData.Contains($Category)) { return }
            foreach ($Scenario in $Script:PromptData[$Category]) { [void]$Combo_Scenario.Items.Add($Scenario) }
            if (-not [string]::IsNullOrWhiteSpace($State.Scenario) -and $Combo_Scenario.Items.Contains($State.Scenario)) {
                $Combo_Scenario.SelectedItem = $State.Scenario
            } elseif ($Combo_Scenario.Items.Count -gt 0) {
                $Combo_Scenario.SelectedIndex = 0
            }
        }

        Function Load-EntryForScenario {
            $State.Scenario = [string]$Combo_Scenario.SelectedItem
            if ([string]::IsNullOrWhiteSpace($State.Scenario)) { return }
            $MatchedProp = Find-IntentPropertyByScenario -Scenario $State.Scenario
            $State.EntryName = if ($null -ne $MatchedProp) { $MatchedProp.Name } else { $State.Scenario }
            $State.IsLoading = $true
            $State.Entry = Ensure-IntentEntry -EntryName $State.EntryName
            $State.Draft = @{}
            foreach ($ModuleKey in $Script:ModuleKeys) {
                $State.Draft[$ModuleKey] = @($State.Entry.$ModuleKey | ForEach-Object { [string]$_ })
            }
            $Text_Key.Text = $State.EntryName
            $State.CurrentModule = [string]$Combo_Module.SelectedItem
            $State.IsLoading = $false
            Load-ModuleItems
        }

        Function Load-ModuleItems {
            $List_Items.Items.Clear()
            $Text_Item.Clear()
            if ($null -eq $State.Entry) { return }
            $ModuleKey = [string]$Combo_Module.SelectedItem
            if ([string]::IsNullOrWhiteSpace($ModuleKey)) { return }
            if (-not $State.Draft.ContainsKey($ModuleKey)) { $State.Draft[$ModuleKey] = @() }
            $Items = @($State.Draft[$ModuleKey])
            foreach ($Item in $Items) { [void]$List_Items.Items.Add([string]$Item) }
        }

        Function Commit-ListToDraft {
            if ($null -eq $State.Entry) { return }
            $ModuleKey = [string]$State.CurrentModule
            if ([string]::IsNullOrWhiteSpace($ModuleKey)) { return }
            $Items = @()
            foreach ($Item in $List_Items.Items) { $Items += [string]$Item }
            $State.Draft[$ModuleKey] = @($Items)
        }

        Function Commit-DraftToEntry {
            if ($null -eq $State.Entry) { return }
            foreach ($ModuleKey in $Script:ModuleKeys) {
                if (-not $State.Draft.ContainsKey($ModuleKey)) { $State.Draft[$ModuleKey] = @() }
                Set-IntentModuleItems -EntryObject $State.Entry -ModuleKey $ModuleKey -Items @($State.Draft[$ModuleKey])
            }
        }

        $Combo_Category.Add_SelectedIndexChanged({ Load-ScenarioCombo })
        $Combo_Scenario.Add_SelectedIndexChanged({ Load-EntryForScenario })
        $Combo_Module.Add_SelectedIndexChanged({
            if (-not $State.IsLoading) {
                Commit-ListToDraft
            }
            $State.CurrentModule = [string]$Combo_Module.SelectedItem
            Load-ModuleItems
        })
        $List_Items.Add_SelectedIndexChanged({ if ($List_Items.SelectedIndex -ge 0) { $Text_Item.Text = [string]$List_Items.SelectedItem } })

        $Button_Add.Add_Click({
            $Value = $Text_Item.Text.Trim()
            if ([string]::IsNullOrWhiteSpace($Value)) { return }
            [void]$List_Items.Items.Add($Value)
            Commit-ListToDraft
        })

        $Button_Update.Add_Click({
            if ($List_Items.SelectedIndex -lt 0) { return }
            $Value = $Text_Item.Text.Trim()
            if ([string]::IsNullOrWhiteSpace($Value)) { return }
            $Index = $List_Items.SelectedIndex
            $List_Items.Items[$Index] = $Value
            $List_Items.SelectedIndex = $Index
            Commit-ListToDraft
        })

        $Button_Delete.Add_Click({
            if ($List_Items.SelectedIndex -lt 0) { return }
            $Index = $List_Items.SelectedIndex
            $List_Items.Items.RemoveAt($Index)
            if ($List_Items.Items.Count -gt 0) { $List_Items.SelectedIndex = [Math]::Min($Index, $List_Items.Items.Count - 1) }
            Commit-ListToDraft
        })

        $Button_Apply.Add_Click({
            try {
                Commit-ListToDraft
                Commit-DraftToEntry
                $NewEntryName = $Text_Key.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($NewEntryName)) { throw "JSON 情境 Key 不可空白。" }
                if ($NewEntryName -ne $State.EntryName) {
                    if ($null -ne $Script:IntentCache.PSObject.Properties[$NewEntryName]) { throw "新 JSON 情境 Key 已存在。" }
                    $Script:IntentCache.PSObject.Properties.Remove($State.EntryName)
                    Add-Member -InputObject $Script:IntentCache -MemberType NoteProperty -Name $NewEntryName -Value $State.Entry
                    $State.EntryName = $NewEntryName
                    $Text_Key.Text = $State.EntryName
                }
                Save-IntentConfig

                # Save-IntentConfig 會重新載入 JSON，因此維護視窗必須重新綁定目前情境物件，避免第二次套用寫到舊物件。
                $MatchedProp = Find-IntentPropertyByScenario -Scenario $State.Scenario
                $State.EntryName = if ($null -ne $MatchedProp) { $MatchedProp.Name } else { $State.EntryName }
                $State.Entry = Ensure-IntentEntry -EntryName $State.EntryName
                $State.Draft = @{}
                foreach ($ModuleKey in $Script:ModuleKeys) {
                    $State.Draft[$ModuleKey] = @($State.Entry.$ModuleKey | ForEach-Object { [string]$_ })
                }
                $Text_Key.Text = $State.EntryName
                $State.CurrentModule = [string]$Combo_Module.SelectedItem

                if ($Script:Combo_Category.Items.Contains($Combo_Category.SelectedItem)) { $Script:Combo_Category.SelectedItem = $Combo_Category.SelectedItem }
                if ($Script:Combo_Scenario.Items.Contains($State.Scenario)) { $Script:Combo_Scenario.SelectedItem = $State.Scenario }
                Refresh-ScenarioRows
                Load-ModuleItems
                [System.Windows.Forms.MessageBox]::Show("設定已儲存並套用到目前模擬畫面。", "套用完成", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                [System.Windows.Forms.MessageBox]::Show("儲存或套用失敗！`n錯誤訊息: $_", "設定維護錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        })

        $Button_Close.Add_Click({ $Form.Close() })

        $InitialCategory = $Script:Combo_Category.SelectedItem
        if ($null -ne $InitialCategory -and $Combo_Category.Items.Contains($InitialCategory)) {
            $Combo_Category.SelectedItem = $InitialCategory
        } elseif ($Combo_Category.Items.Count -gt 0) {
            $Combo_Category.SelectedIndex = 0
        }
        Load-ScenarioCombo
        Load-EntryForScenario

        [void]$Form.ShowDialog($MainForm)
    }

    # ------------------------------------------
    # 8. 元件事件連結 (Event Bindings)
    # ------------------------------------------
    $Script:Combo_Category.Add_SelectedIndexChanged({
        $SelectedCategory = $Script:Combo_Category.SelectedItem
        $Script:Combo_Scenario.Items.Clear()
        $Script:TextBox_Output.Clear()
        
        if ($null -ne $SelectedCategory -and $Script:PromptData.Contains($SelectedCategory)) {
            foreach ($Scenario in $Script:PromptData[$SelectedCategory]) {
                [void]$Script:Combo_Scenario.Items.Add($Scenario)
            }
            $Script:Combo_Scenario.Enabled = $true
            $Script:Combo_Scenario.SelectedIndex = 0
        } else {
            $Script:Combo_Scenario.Enabled = $false
        }
    })

    $Script:Combo_Scenario.Add_SelectedIndexChanged({
        Refresh-ScenarioRows
    })

    foreach ($Key in $Script:DGVList.Keys) {
        $DGV = $Script:DGVList[$Key]
        
        $DGV.Add_CellContentClick({
            param($sender, $e)
            if ($sender.Columns[$e.ColumnIndex].Name -eq "Select") {
                $sender.EndEdit()
            }
        })
        
        $DGV.Add_CellValueChanged({
            Update-PromptOutput
        })
    }

    Function Show-PersonalPromptDialog {
        $Store = Load-PersonalPromptStore
        $Form = New-Object System.Windows.Forms.Form
        $Form.Text = "個人化提示詞庫"
        $Form.Size = New-Object System.Drawing.Size(900, 560)
        $Form.StartPosition = "CenterParent"
        $Form.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 11)

        $Label_Title = New-Object System.Windows.Forms.Label
        $Label_Title.Text = "儲存標題："
        $Label_Title.Location = New-Object System.Drawing.Point(20, 20)
        $Label_Title.Size = New-Object System.Drawing.Size(100, 25)
        $Form.Controls.Add($Label_Title)

        $Text_Title = New-Object System.Windows.Forms.TextBox
        $Text_Title.Location = New-Object System.Drawing.Point(120, 18)
        $Text_Title.Size = New-Object System.Drawing.Size(500, 25)
        $CurrentCategory = [string]$Script:Combo_Category.SelectedItem
        $CurrentScenario = [string]$Script:Combo_Scenario.SelectedItem
        $DefaultTitleTime = Get-Date -Format "yyyyMMdd_HHmm"
        $Text_Title.Text = "$CurrentScenario - $DefaultTitleTime"
        $Form.Controls.Add($Text_Title)

        $Button_SaveCurrent = New-Object System.Windows.Forms.Button
        $Button_SaveCurrent.Text = "儲存目前預覽"
        $Button_SaveCurrent.Location = New-Object System.Drawing.Point(640, 15)
        $Button_SaveCurrent.Size = New-Object System.Drawing.Size(120, 32)
        $Button_SaveCurrent.BackColor = [System.Drawing.Color]::LightGreen
        $Form.Controls.Add($Button_SaveCurrent)

        $Button_Close = New-Object System.Windows.Forms.Button
        $Button_Close.Text = "關閉"
        $Button_Close.Location = New-Object System.Drawing.Point(775, 15)
        $Button_Close.Size = New-Object System.Drawing.Size(90, 32)
        $Form.Controls.Add($Button_Close)

        $Label_List = New-Object System.Windows.Forms.Label
        $Label_List.Text = "已儲存提示詞："
        $Label_List.Location = New-Object System.Drawing.Point(20, 60)
        $Label_List.Size = New-Object System.Drawing.Size(150, 25)
        $Form.Controls.Add($Label_List)

        $List_Saved = New-Object System.Windows.Forms.ListBox
        $List_Saved.Location = New-Object System.Drawing.Point(20, 90)
        $List_Saved.Size = New-Object System.Drawing.Size(360, 330)
        $List_Saved.HorizontalScrollbar = $true
        $Form.Controls.Add($List_Saved)

        $Text_Detail = New-Object System.Windows.Forms.TextBox
        $Text_Detail.Location = New-Object System.Drawing.Point(400, 90)
        $Text_Detail.Size = New-Object System.Drawing.Size(465, 330)
        $Text_Detail.Multiline = $true
        $Text_Detail.ReadOnly = $true
        $Text_Detail.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
        $Text_Detail.Font = New-Object System.Drawing.Font("Consolas", 10)
        $Form.Controls.Add($Text_Detail)

        $Button_Load = New-Object System.Windows.Forms.Button
        $Button_Load.Text = "載入到預覽區"
        $Button_Load.Location = New-Object System.Drawing.Point(400, 435)
        $Button_Load.Size = New-Object System.Drawing.Size(130, 35)
        $Form.Controls.Add($Button_Load)

        $Button_Delete = New-Object System.Windows.Forms.Button
        $Button_Delete.Text = "刪除選取"
        $Button_Delete.Location = New-Object System.Drawing.Point(545, 435)
        $Button_Delete.Size = New-Object System.Drawing.Size(110, 35)
        $Form.Controls.Add($Button_Delete)

        $Label_Note = New-Object System.Windows.Forms.Label
        $Label_Note.Text = "說明：個人化資料存放於 PersonalPromptStore.json，只保存綜合預覽區文字與當時類別/情境，不影響原本模擬模板。"
        $Label_Note.Location = New-Object System.Drawing.Point(20, 485)
        $Label_Note.Size = New-Object System.Drawing.Size(845, 35)
        $Form.Controls.Add($Label_Note)

        Function Get-StoreItems { return @($Store.Items) }

        Function Get-SelectedStoreItem {
            if ($List_Saved.SelectedIndex -lt 0) { return $null }
            $Id = [string]$List_Saved.SelectedValue
            foreach ($Item in Get-StoreItems) { if ([string]$Item.Id -eq $Id) { return $Item } }
            return $null
        }

        Function Reload-SavedList {
            $Table = New-Object System.Data.DataTable
            [void]$Table.Columns.Add("Id", [string])
            [void]$Table.Columns.Add("Display", [string])
            foreach ($Item in (Get-StoreItems | Sort-Object UpdatedAt -Descending)) {
                $Row = $Table.NewRow()
                $Row["Id"] = [string]$Item.Id
                $Row["Display"] = "[$($Item.UpdatedAt)] $($Item.Scenario) - $($Item.Title)"
                [void]$Table.Rows.Add($Row)
            }
            $List_Saved.DataSource = $Table
            $List_Saved.DisplayMember = "Display"
            $List_Saved.ValueMember = "Id"
        }

        $List_Saved.Add_SelectedIndexChanged({
            $Item = Get-SelectedStoreItem
            if ($null -eq $Item) { $Text_Detail.Clear(); return }
            $Text_Detail.Text = "標題：$($Item.Title)`r`n類別：$($Item.Category)`r`n情境：$($Item.Scenario)`r`n建立：$($Item.CreatedAt)`r`n更新：$($Item.UpdatedAt)`r`n`r`n$($Item.PromptText)"
        })

        $Button_SaveCurrent.Add_Click({
            try {
                if ([string]::IsNullOrWhiteSpace($Script:TextBox_Output.Text)) {
                    [System.Windows.Forms.MessageBox]::Show("綜合預覽區沒有內容，請先產生或編輯提示詞。", "無法儲存", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
                    return
                }
                $Title = $Text_Title.Text.Trim()
                if ([string]::IsNullOrWhiteSpace($Title)) { $Title = "未命名提示詞" }
                $Item = New-PersonalPromptItem -Title $Title -Category ([string]$Script:Combo_Category.SelectedItem) -Scenario ([string]$Script:Combo_Scenario.SelectedItem) -PromptText $Script:TextBox_Output.Text
                $Items = @($Store.Items)
                $Items += $Item
                $Store.Items = @($Items)
                Save-PersonalPromptStore -Store $Store
                $Store = Load-PersonalPromptStore
                Reload-SavedList
                [System.Windows.Forms.MessageBox]::Show("目前提示詞已儲存到個人化提示詞庫。", "儲存完成", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                [System.Windows.Forms.MessageBox]::Show("儲存個人化提示詞失敗！`n錯誤訊息: $_", "個人化錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        })

        $Button_Load.Add_Click({
            $Item = Get-SelectedStoreItem
            if ($null -eq $Item) { return }
            $Script:TextBox_Output.Text = [string]$Item.PromptText
            $Form.Close()
        })

        $Button_Delete.Add_Click({
            $Item = Get-SelectedStoreItem
            if ($null -eq $Item) { return }
            $Confirm = [System.Windows.Forms.MessageBox]::Show("確定刪除此個人化提示詞？`n$($Item.Title)", "確認刪除", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
            if ($Confirm -ne [System.Windows.Forms.DialogResult]::Yes) { return }
            $Store.Items = @((Get-StoreItems) | Where-Object { [string]$_.Id -ne [string]$Item.Id })
            Save-PersonalPromptStore -Store $Store
            $Store = Load-PersonalPromptStore
            $Text_Detail.Clear()
            Reload-SavedList
        })

        $Button_Close.Add_Click({ $Form.Close() })
        Reload-SavedList
        [void]$Form.ShowDialog($MainForm)
    }

    Function Get-AiModuleSplitPrompt {
@"
你是 PromptEditors 的八大模組拆解助理。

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

【請在這裡貼上原始提示詞】
"@
    }

    Function Show-SemiAutoImportDialog {
        Reload-IntentConfig

        $SelectedCategory = [string]$Script:Combo_Category.SelectedItem
        $SelectedScenario = [string]$Script:Combo_Scenario.SelectedItem
        if ([string]::IsNullOrWhiteSpace($SelectedCategory)) {
            $SelectedCategory = [string]($Script:PromptData.Keys | Select-Object -First 1)
        }
        if ([string]::IsNullOrWhiteSpace($SelectedScenario) -and -not [string]::IsNullOrWhiteSpace($SelectedCategory)) {
            $SelectedScenario = [string]($Script:PromptData[$SelectedCategory] | Select-Object -First 1)
        }

        $MatchedProp = Find-IntentPropertyByScenario -Scenario $SelectedScenario
        $TargetKey = if ($null -ne $MatchedProp) { $MatchedProp.Name } else { $SelectedScenario }

        $Form = New-Object System.Windows.Forms.Form
        $Form.Text = "半自動匯入 AI 模組 JSON"
        $Form.Size = New-Object System.Drawing.Size(960, 720)
        $Form.StartPosition = "CenterParent"
        $Form.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 10)

        $Label_Category = New-Object System.Windows.Forms.Label
        $Label_Category.Text = "主類別："
        $Label_Category.Location = New-Object System.Drawing.Point(20, 15)
        $Label_Category.Size = New-Object System.Drawing.Size(80, 25)
        $Form.Controls.Add($Label_Category)

        $Combo_Category = New-Object System.Windows.Forms.ComboBox
        $Combo_Category.Location = New-Object System.Drawing.Point(100, 12)
        $Combo_Category.Size = New-Object System.Drawing.Size(330, 25)
        $Combo_Category.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        foreach ($Category in $Script:PromptData.Keys) { [void]$Combo_Category.Items.Add($Category) }
        $Form.Controls.Add($Combo_Category)

        $Label_Scenario = New-Object System.Windows.Forms.Label
        $Label_Scenario.Text = "具體情境："
        $Label_Scenario.Location = New-Object System.Drawing.Point(450, 15)
        $Label_Scenario.Size = New-Object System.Drawing.Size(90, 25)
        $Form.Controls.Add($Label_Scenario)

        $Combo_Scenario = New-Object System.Windows.Forms.ComboBox
        $Combo_Scenario.Location = New-Object System.Drawing.Point(540, 12)
        $Combo_Scenario.Size = New-Object System.Drawing.Size(380, 25)
        $Combo_Scenario.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        $Form.Controls.Add($Combo_Scenario)

        $Label_Info = New-Object System.Windows.Forms.Label
        $Label_Info.Text = "匯入目標：$SelectedCategory / $SelectedScenario    寫入 Key：$TargetKey"
        $Label_Info.Location = New-Object System.Drawing.Point(20, 45)
        $Label_Info.Size = New-Object System.Drawing.Size(900, 25)
        $Form.Controls.Add($Label_Info)

        $Text_Instructions = New-Object System.Windows.Forms.TextBox
        $Text_Instructions.Location = New-Object System.Drawing.Point(20, 75)
        $Text_Instructions.Size = New-Object System.Drawing.Size(900, 90)
        $Text_Instructions.Multiline = $true
        $Text_Instructions.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
        $Text_Instructions.ReadOnly = $true
        $Text_Instructions.Text = "操作流程：`r`n1. 按「複製 AI 拆解提示詞」，貼到外部 AI。`r`n2. 將 AI 產出的八大模組 JSON 存成 .json 檔。`r`n3. 按「匯入 AI 模組 JSON」檢查內容。`r`n4. 按「套用到 ScenarioIntentConfig.json」才會寫入選定情境。"
        $Form.Controls.Add($Text_Instructions)

        $Button_CopyPrompt = New-Object System.Windows.Forms.Button
        $Button_CopyPrompt.Text = "複製 AI 拆解提示詞"
        $Button_CopyPrompt.Location = New-Object System.Drawing.Point(20, 175)
        $Button_CopyPrompt.Size = New-Object System.Drawing.Size(170, 35)
        $Form.Controls.Add($Button_CopyPrompt)

        $Button_ImportJson = New-Object System.Windows.Forms.Button
        $Button_ImportJson.Text = "匯入 AI 模組 JSON"
        $Button_ImportJson.Location = New-Object System.Drawing.Point(205, 175)
        $Button_ImportJson.Size = New-Object System.Drawing.Size(170, 35)
        $Form.Controls.Add($Button_ImportJson)

        $Button_Apply = New-Object System.Windows.Forms.Button
        $Button_Apply.Text = "套用到 ScenarioIntentConfig.json"
        $Button_Apply.Location = New-Object System.Drawing.Point(390, 175)
        $Button_Apply.Size = New-Object System.Drawing.Size(240, 35)
        $Button_Apply.BackColor = [System.Drawing.Color]::LightGreen
        $Form.Controls.Add($Button_Apply)

        $Button_Close = New-Object System.Windows.Forms.Button
        $Button_Close.Text = "關閉"
        $Button_Close.Location = New-Object System.Drawing.Point(645, 175)
        $Button_Close.Size = New-Object System.Drawing.Size(100, 35)
        $Form.Controls.Add($Button_Close)

        $Label_Status = New-Object System.Windows.Forms.Label
        $Label_Status.Text = "尚未匯入。"
        $Label_Status.Location = New-Object System.Drawing.Point(20, 220)
        $Label_Status.Size = New-Object System.Drawing.Size(900, 25)
        $Form.Controls.Add($Label_Status)

        $TextBoxes = @{}
        $x1 = 20
        $x2 = 485
        $y = 250
        $w = 435
        $h = 82

        for ($i = 0; $i -lt $Script:ModuleKeys.Count; $i++) {
            $ModuleKey = $Script:ModuleKeys[$i]
            $x = if ($i % 2 -eq 0) { $x1 } else { $x2 }
            if ($i -gt 0 -and $i % 2 -eq 0) { $y += 112 }

            $Label_Module = New-Object System.Windows.Forms.Label
            $Label_Module.Text = $ModuleKey
            $Label_Module.Location = New-Object System.Drawing.Point($x, $y)
            $Label_Module.Size = New-Object System.Drawing.Size($w, 20)
            $Form.Controls.Add($Label_Module)

            $Text_Module = New-Object System.Windows.Forms.TextBox
            $Text_Module.Location = New-Object System.Drawing.Point($x, ($y + 22))
            $Text_Module.Size = New-Object System.Drawing.Size($w, $h)
            $Text_Module.Multiline = $true
            $Text_Module.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
            $Text_Module.Font = New-Object System.Drawing.Font("Microsoft JhengHei", 10)
            $Form.Controls.Add($Text_Module)
            $TextBoxes[$ModuleKey] = $Text_Module
        }

        Function Update-SemiAutoScenarioList {
            $Combo_Scenario.Items.Clear()
            $Category = [string]$Combo_Category.SelectedItem
            if (-not [string]::IsNullOrWhiteSpace($Category) -and $Script:PromptData.Contains($Category)) {
                foreach ($ScenarioItem in $Script:PromptData[$Category]) { [void]$Combo_Scenario.Items.Add($ScenarioItem) }
            }
            if ($Combo_Scenario.Items.Count -gt 0) { $Combo_Scenario.SelectedIndex = 0 }
        }

        Function Update-SemiAutoTargetKey {
            $CategoryText = [string]$Combo_Category.SelectedItem
            $ScenarioText = [string]$Combo_Scenario.SelectedItem
            $Matched = Find-IntentPropertyByScenario -Scenario $ScenarioText
            $Script:SemiAutoTargetKey = if ($null -ne $Matched) { $Matched.Name } else { $ScenarioText }
            $Label_Info.Text = "匯入目標：$CategoryText / $ScenarioText    寫入 Key：$Script:SemiAutoTargetKey"
        }

        $Combo_Category.Add_SelectedIndexChanged({ Update-SemiAutoScenarioList; Update-SemiAutoTargetKey })
        $Combo_Scenario.Add_SelectedIndexChanged({ Update-SemiAutoTargetKey })
        if (-not [string]::IsNullOrWhiteSpace($SelectedCategory) -and $Combo_Category.Items.Contains($SelectedCategory)) { $Combo_Category.SelectedItem = $SelectedCategory }
        elseif ($Combo_Category.Items.Count -gt 0) { $Combo_Category.SelectedIndex = 0 }
        if (-not [string]::IsNullOrWhiteSpace($SelectedScenario) -and $Combo_Scenario.Items.Contains($SelectedScenario)) { $Combo_Scenario.SelectedItem = $SelectedScenario }
        Update-SemiAutoTargetKey

        $Button_CopyPrompt.Add_Click({
            [System.Windows.Forms.Clipboard]::SetText((Get-AiModuleSplitPrompt))
            $Label_Status.Text = "已複製 AI 拆解提示詞，請貼到外部 AI 使用。"
        })

        $Button_ImportJson.Add_Click({
            $Dialog = New-Object System.Windows.Forms.OpenFileDialog
            $Dialog.Filter = "JSON files (*.json)|*.json|All files (*.*)|*.*"
            if ($Dialog.ShowDialog($Form) -eq [System.Windows.Forms.DialogResult]::OK) {
                try {
                    $JsonText = [System.IO.File]::ReadAllText($Dialog.FileName, [System.Text.Encoding]::UTF8)
                    $Obj = ConvertFrom-Json -InputObject $JsonText
                    foreach ($ModuleKey in $Script:ModuleKeys) {
                        $Prop = $Obj.PSObject.Properties[$ModuleKey]
                        if ($null -eq $Prop -or $null -eq $Prop.Value) {
                            $TextBoxes[$ModuleKey].Text = ""
                        } elseif ($Prop.Value -is [System.Array]) {
                            $TextBoxes[$ModuleKey].Text = (@($Prop.Value) | ForEach-Object { [string]$_ }) -join [Environment]::NewLine
                        } else {
                            $TextBoxes[$ModuleKey].Text = [string]$Prop.Value
                        }
                    }
                    $Label_Status.Text = "已匯入 AI 模組 JSON，請檢查八大模組內容。"
                } catch {
                    [System.Windows.Forms.MessageBox]::Show("匯入失敗：$($_.Exception.Message)", "錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
                }
            }
        })

        $Button_Apply.Add_Click({
            try {
                $SelectedScenario = [string]$Combo_Scenario.SelectedItem
                if ([string]::IsNullOrWhiteSpace($SelectedScenario)) { throw "請先選擇具體情境。" }
                Update-SemiAutoTargetKey
                $TargetKey = $Script:SemiAutoTargetKey
                $Entry = Ensure-IntentEntry -EntryName $TargetKey
                foreach ($ModuleKey in $Script:ModuleKeys) {
                    $NewItems = @(
                        $TextBoxes[$ModuleKey].Lines |
                        ForEach-Object { ([string]$_).Trim() } |
                        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
                    )
                    $OldProp = $Entry.PSObject.Properties[$ModuleKey]
                    $OldItems = if ($null -ne $OldProp -and $null -ne $OldProp.Value) { @($OldProp.Value) } else { @() }
                    Set-IntentModuleItems -EntryObject $Entry -ModuleKey $ModuleKey -Items (Get-UniqueArray (@($OldItems) + @($NewItems)))
                }
                Save-IntentConfig
                Refresh-ScenarioRows
                $Label_Status.Text = "已套用到 ScenarioIntentConfig.json，並合併到選定情境：$SelectedScenario"
                [System.Windows.Forms.MessageBox]::Show("已套用到 ScenarioIntentConfig.json。", "完成", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                [System.Windows.Forms.MessageBox]::Show("套用失敗：$($_.Exception.Message)", "錯誤", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        })

        $Button_Close.Add_Click({ $Form.Close() })
        [void]$Form.ShowDialog($MainForm)
    }

    $Button_Copy.Add_Click({
        if ([string]::IsNullOrWhiteSpace($Script:TextBox_Output.Text)) {
            [System.Windows.Forms.MessageBox]::Show("目前預覽區沒有內容，請先勾選提示詞模塊！", "提示", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [System.Windows.Forms.Clipboard]::SetText($Script:TextBox_Output.Text)
            [System.Windows.Forms.MessageBox]::Show("提示詞已成功複製到剪貼簿！`n您可以直接貼到 AI 對話框中使用。", "複製成功", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        }
    })

    $Button_Reset.Add_Click({
        foreach ($Key in $Script:DGVList.Keys) {
            $DGV = $Script:DGVList[$Key]
            foreach ($Row in $DGV.Rows) {
                $Row.Cells["Select"].Value = $false
            }
        }
        $Script:TextBox_Output.Clear()
    })


    $Button_SemiAutoImport.Add_Click({
        Show-SemiAutoImportDialog
    })


    $Button_Personal.Add_Click({
        Show-PersonalPromptDialog
    })

    $Button_Maintenance.Add_Click({
        Show-IntentMaintenanceDialog
    })
    # ------------------------------------------
    # 9. 初始化啟動
    # ------------------------------------------
    foreach ($Category in $Script:PromptData.Keys) {
        [void]$Script:Combo_Category.Items.Add($Category)
    }

    if ($Script:Combo_Category.Items.Count -gt 0) {
        $Script:Combo_Category.SelectedIndex = 0
    }

    [void]$MainForm.ShowDialog()

} catch {
    Write-Host "============== 發生嚴重錯誤 ==============" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    Write-Host "======================================" -ForegroundColor Red
    Read-Host "請按 Enter 鍵結束"
}
