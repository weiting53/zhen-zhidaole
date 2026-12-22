<p align="center"><img src="docs/icon.png" width="128" alt="朕知道了"></p>

<h1 align="center">朕知道了</h1>

<p align="center"><b>每天早上，五位 AI 大臣把你的待辦寫成奏摺。你只要批一句：朕知道了。</b></p>

![朕知道了：上朝、聽大臣啟奏、看待裁示](docs/demo.gif)

把「今天要做什麼」變成一場早朝：AI 扮演你的文武百官，讀你的帳本、排今天的行程、提醒截止日，寫成一份**奏摺**，再打開成一個像乙女遊戲的網頁——點大臣，聽他啟奏。

- **不是聊天機器人，是一套制度**：五個角色各管一塊（行程、本業、學習、副業、情報），每天照固定流程跑，進度記在你電腦上的純文字帳本裡。
- **人物隨你定**：稱呼、官職、姓名、個性、立繪都能改。想被叫「女皇」「主公」「船長」都行。
- **用你自己的 AI**：Claude 訂閱、Anthropic API key、ChatGPT 帳號、OpenAI API key 四選一。
- **省 token**：一場早朝實測約 1.7 萬 tokens（見[省 token 設計](#省-token-設計)）。
- **資料在你手上**：全部是桌面資料夾裡的 Markdown 檔，可以自己打開看、自己改。

English summary at the [bottom](#english).

---

## 目錄
- [長什麼樣子](#長什麼樣子)
- [安裝](#安裝)
- [第一次使用：登基](#第一次使用登基)
- [每天怎麼用](#每天怎麼用)
- [自訂你的朝堂](#自訂你的朝堂)
- [接上你的 AI](#接上你的-ai)
- [省 token 設計](#省-token-設計)
- [資料夾裡有什麼](#資料夾裡有什麼)
- [隱私與安全](#隱私與安全)
- [macOS／Linux](#macoslinux)
- [常見問題](#常見問題)

---

## 長什麼樣子

### 一、奏摺網頁
每天的奏摺會變成一個網頁。手上拿著玉簡的大臣有事啟奏，點他就開始一句一句說；表格會變成卷軸攤開。

![早朝畫面：首輔開朝](docs/screenshot-opening.jpg)

![點丞相，聽今日三事](docs/screenshot-minister.jpg)

右上角可以直接看今日行程、近期截止，以及**待裁示**——需要你決定的事，一天最多三條：

![待陛下裁示](docs/screenshot-ask.jpg)

線上試玩（示範資料）：<https://weiting53.github.io/zhen-zhidaole/docs/demo.html>

### 二、批閱（回覆奏摺）
按網頁右上的「上朝批閱」或桌面的「批閱奏摺」，會開一個對話視窗。下面是模擬畫面：

```text
首輔 楚念蒔：陛下，臣已讀今日奏摺。裁示有兩條：一是工廠若今天不回單價，
            要不要先用去年價格加 3% 出草稿；二是展覽只報三月那一場。
            陛下想先回哪一條？

你：1 准，2 准。另外報價單下午做完了。記一下：下週三要跟會計對帳。

首輔 楚念蒔：臣遵旨。
            ・丞相已把「大成公司年度報價單」記為完成。
            ・展覽報三月場，丞相列入帳本，報名截止 1/15。
            ・「下週三跟會計對帳」是本業的事，已交丞相；
              陛下，這件事有沒有非完成不可的期限？

你：沒有，當天對完就好。退朝。

首輔 楚念蒔：各府的帳都記好了。陛下今天辛苦了，早點歇息。
```

### 三、奏摺本身
奏摺是一份普通的 Markdown 檔（`奏摺/2026-12-22.md`），不開網頁也能直接讀：

```markdown
## 丞相：今日三事
1. [P0] 大成公司年度報價單 — 向工廠確認新單價（2 小時）｜截止 12/24，剩 2 天
2. [P2] 第四季業績報告 — 先匯出 10–12 月出貨資料（0.5 小時）｜截止 12/30，剩 8 天
3. [P3] 明年展覽攤位報名 — 比較兩個展的費用（0.5 小時）｜截止 1/15，剩 24 天
- 諫言：報價單剩兩天，工廠今天沒回就來不及。臣建議上午十點前先打電話，不要等信。
```

---

## 安裝

需要：**Windows 10 或 11**，以及下面任一種 AI 帳號（安裝時選）。

- Claude Pro／Max 訂閱
- Anthropic API key
- ChatGPT 付費帳號
- OpenAI API key

步驟（約 5 分鐘）：

1. 按這個頁面右上方綠色的 **Code** → **Download ZIP**。
2. **解壓縮**（對 ZIP 按右鍵 →「解壓縮全部」），不要直接在 ZIP 裡面點。
3. 打開解壓後的資料夾，雙擊 **`安裝.cmd`**。
   - 跳出「Windows 已保護您的電腦」→ 按「其他資訊」→「仍要執行」。
4. 安裝程式會問五件事，不確定就按 Enter 用預設值：
   1. 複製「朝堂」資料夾到桌面
   2. 沒有 Git 的話幫你裝（Claude Code 在 Windows 需要）
   3. **選 AI**（四選一），沒裝對應的工具就幫你裝；選 API key 的話請你貼上
   4. 在桌面建立「上朝」「批閱奏摺」兩個圖示
   5. 要不要每天自動早朝（預設 08:30）、自動退朝（預設關）
5. 完成後桌面會多出「朝堂」資料夾和兩個圖示。

會寫程式的人也可以用 git：

```powershell
git clone https://github.com/weiting53/zhen-zhidaole.git
cd zhen-zhidaole
.\安裝.cmd
```

**更新**：重新下載、再跑一次 `安裝.cmd`。只更新程式檔，不會動你的帳本、奏摺、名冊和官員設定。
**移除**：雙擊 `解除安裝.cmd`。移除圖示、排程和存好的 API key；桌面的朝堂資料夾會留著。

---

## 第一次使用：登基

雙擊桌面的 **上朝**。用帳號登入的人，第一次會先被要求登入。接著首輔會帶你做初次設定，一次只問一題，大約 10 分鐘：

```text
首輔 楚念蒔：陛下萬安，臣是首輔楚念蒔。往後每天早上，臣會帶百官把陛下今天
            該做的事整理成一份奏摺，陛下只要看、回覆就好。
            陛下要用現成的班底，還是自己定？

你：自己定。叫我主公，丞相改名叫諸葛亮，個性毒舌一點。

首輔 楚念蒔：遵命，主公。丞相已更名諸葛亮，說話會直接些。其他位子要改嗎？

你：不用了。

首輔 楚念蒔：好。主公做什麼工作？平常一天大概在忙哪些事？
……
```

會問的事：怎麼稱呼你和家人、做什麼工作、每週固定行程、手上有哪些事和期限、工作檔案放哪裡、想學什麼、有沒有副業或興趣專案、想讓刺史留意哪些消息。任何一題都可以說「跳過」。

答案會寫進各府的帳本，之後的早朝就靠這些帳。

---

## 每天怎麼用

- **早上**：雙擊「上朝」。有開自動早朝的話，時間一到奏摺網頁會自己打開。
- **看奏摺**：點有玉簡的大臣聽他說；右上角看行程、截止、待裁示。
- **回覆**：按「上朝批閱」，直接打字，例如「1 准、2 駁」。
- **想到新的事**：「記一下：週五前要交報價單」。首輔會判斷歸誰管，問清楚期限。
- **做完了**：「報價單做完了」。
- **收工**：「退朝」，今天的進度會記回帳本。
- **找特定的人**：「丞相，這件事來得及嗎？」「國師，教我這個文法」「將軍，我有個點子」。

五位大臣的分工（預設）：

- **首輔 楚念蒔**｜溫柔細心｜主持朝會、排行程、家人與私事、電腦狀況
- **丞相 沈潮安**｜冷靜話少｜本業工作、截止日、每天排出最該做的三件事，做不完會直說
- **國師 林嶼箏**｜耐心溫和｜你想學的東西，依你忙不忙調整每天份量
- **將軍 宋至舟**｜活潑、鬼點子多｜副業與興趣專案，提醒別爛尾；你忙的時候自動閉嘴
- **刺史 江遠書**｜見聞廣、重實證｜每週一、四上網找你關心的消息，附來源連結

幾條寫死的規矩，讓它不煩人：

- 待裁示每天最多三條，**每件事只問一次**，沒回就擱置，不會天天追問。
- 本業吃緊時，國師減量、將軍只說一句。
- 查不到的事標「未確認」，不編造。
- 寄信、發文、付款這類對外動作，一律先問你。

---

## 自訂你的朝堂

![自訂班底：稱呼改成船長，四位官員](docs/screenshot-custom.jpg)

*上圖：把稱呼改成「船長」、官職改成副艦長／輪機長／領航員／通訊官、讓一位休沐。*

最簡單的方法是**直接跟首輔說**：

- 「幫丞相改名叫諸葛亮」
- 「以後叫我女皇」
- 「把將軍的個性改穩重一點」
- 「讓國師休沐」（之後早朝就不出現）
- 「重新登基」（整個重設，舊帳本保留）

想自己動手，改這三個地方：

1. **`朝堂/首輔府/名冊.json`**——班底的唯一來源，網頁也讀它：
   ```json
   {
     "court": "朝堂",
     "sovereign": "陛下",
     "self": "臣",
     "ministers": [
       { "id": "chengxiang", "rank": "大丞相", "key": "丞相", "name": "沈潮安",
         "duty": "本業・工作任務", "file": "官員/沈潮安.md", "active": true,
         "img": "chengxiang.webp", "color": "#5b8fc7",
         "scroll": "〈{t}〉。請陛下過目。", "none": "今日無事。" }
     ]
   }
   ```
   - `sovereign`／`self`：大臣怎麼叫你、怎麼自稱
   - `rank`／`name`／`duty`：官職、姓名、名牌下的小字
   - `key`：奏摺章節標題用來認人的詞（改了官職要一起改）
   - `active`：`false` 就是休沐
   - `img`／`color`：立繪檔名、代表色
   - `scroll`／`none`：網頁上兩句固定台詞
2. **`朝堂/官員/*.md`**——每位大臣的個性、職掌、做事規則、說話範例。這是角色的靈魂，寫得越具體越像。
3. **`朝堂/首輔府/朝堂素材/`**——立繪與背景。換圖方法見裡面的 `說明.md`。

位子固定五個（一位主持人＋四位），可以少、不能多。

---

## 接上你的 AI

安裝時選一種，之後想換就重跑 `安裝.cmd`，或直接改 `朝堂/首輔府/設定.json`：

```json
{
  "engine": "claude",
  "model": "",
  "morningModel": "sonnet",
  "eveningModel": "haiku",
  "env": {}
}
```

- `engine`：`claude`（Claude Code）或 `codex`（OpenAI Codex CLI）
- `model`：你親自對話時用的模型；留空就用工具的預設
- `morningModel`／`eveningModel`：自動早朝、自動退朝用的模型。退朝只是記帳，用便宜的就夠
- `env`：額外的環境變數，例如走公司閘道或相容 API 時填 `{"ANTHROPIC_BASE_URL": "https://..."}`

**API key 存在哪**：安裝時貼上的 key 會用 Windows 內建的加密（DPAPI，只有你這個 Windows 帳號解得開）存到 `%LOCALAPPDATA%\chaotang\keys\`，只在朝堂啟動時載入，不會寫進朝堂資料夾，也不會變成整台電腦的環境變數。

**兩種引擎的測試狀況**（誠實版）：

- Codex CLI：自動早朝已實測，從啟動到寫出奏摺 64 秒。
- Claude Code：這套制度原本就是在 Claude Code 上每天跑出來的；但這個安裝版的啟動腳本還沒有在 Claude Code 上完整實測過一次。遇到問題請開 issue。

其他能讀資料夾的 AI 工具（Cursor、Gemini CLI 等）：在「朝堂」資料夾開啟後說「上朝」就能用，規則寫在 `AGENTS.md`；只是沒有桌面按鈕和自動排程。

---

## 省 token 設計

實測：一場完整的自動早朝（Codex CLI，預設模型，三件任務的帳本）共用 **17,489 tokens**。帳本越長用越多。

怎麼省的：

1. **卷宗**：啟動時，腳本先把規章、流程、名冊、官員設定、各府帳本、最近一份奏摺**併成一個檔**，連今天日期、硬碟空間、排程狀況都先查好寫進去。AI 只讀一次，不用來回開十幾個檔。對話結束卷宗就刪掉。
2. **網頁不經 AI**：奏摺轉網頁是純腳本，零 token。
3. **分時段選模型**：自動早朝與自動退朝可以各指定便宜的模型。
4. **不派子代理**：整場朝會在一個對話裡依序做完。
5. **查進度只看檔名和修改時間**：一天最多查三個資料夾，非必要不打開檔案內容。
6. **上網有配額**：只有刺史在週一、週四查，一次最多三次搜尋。
7. **帳本定期歸檔**：完成超過七天的項目搬到 `歸檔.md`，朝會不讀歸檔。帳本超過三萬字時首輔會提醒你。
8. **休沐的官員不讀設定檔**。
9. **自動退朝預設關閉**：需要時再開。

還想更省：把 `morningModel` 換成更便宜的模型、讓用不到的官員休沐、把刺史的巡查日改少（改 `朝堂/首輔府/朝會流程.md`）。

---

## 資料夾裡有什麼

```text
朝堂/
├─ 上朝.cmd、批閱奏摺.cmd      桌面圖示指向這裡
├─ 朝堂規章.md                 總則：誰是誰、說什麼話會叫到誰、共同守則
├─ CLAUDE.md、AGENTS.md        給 AI 工具看的入口
├─ 官員/                       五位大臣的人物設定
├─ 首輔府/
│  ├─ 名冊.json                稱呼、官職、姓名、立繪
│  ├─ 設定.json                用哪個 AI、哪個模型
│  ├─ 登基.md                  初次設定的問題
│  ├─ 朝會流程.md              早朝、退朝的步驟與奏摺格式
│  ├─ 私務帳.md、待問.md        首輔的帳
│  ├─ 朝堂.ps1                 啟動程式（彙整卷宗、呼叫 AI）
│  ├─ 奏摺轉網頁.ps1、奏摺樣板.html
│  └─ 朝堂素材/                立繪與背景
├─ 丞相府/主線帳本.md           本業任務的唯一總帳
├─ 國師府/修習總綱.md           學習目標與進度
├─ 將軍府/專案總覽.md           副業與興趣專案
├─ 刺史府/機會雷達.md           關心的方向、報過的消息
└─ 奏摺/                       每天一份 .md 和 .html
```

所有規則都是白話寫的 Markdown。**想改流程，直接改字就好**，不用寫程式。

---

## 隱私與安全

- 帳本、奏摺都只存在你的電腦。AI 處理時，讀到的內容會送到你選的 AI 服務（Anthropic 或 OpenAI），適用它們的資料政策。
- 自動早朝／退朝在無人看管下執行，所以權限設得很緊：可以**讀**桌面與文件資料夾，只能**寫**朝堂資料夾，不能執行其他程式（Codex 用它的 workspace-write 沙箱）。
- 你親自對話時，權限依 AI 工具自己的詢問機制。
- 奏摺網頁會從 Google Fonts 載入字型；斷網也能看，只是字型不同。

---

## macOS／Linux

目前自動安裝、桌面按鈕、排程、轉網頁都只有 Windows 版。其他系統可以手動用核心功能：

```bash
git clone https://github.com/weiting53/zhen-zhidaole.git
cd zhen-zhidaole/朝堂
claude "上朝"      # 或 codex "上朝"
```

少了卷宗和網頁，但登基、早朝、批閱、帳本都能用。歡迎 PR 補上 shell 版腳本。

---

## 常見問題

**要花多少錢？**
用訂閱帳號就吃訂閱的額度。用 API key 的話，一場早朝實測約 1.7 萬 tokens，實際金額看你選的模型，請對照各家的定價頁。

**電腦關著，自動早朝會跑嗎？**
不會在關機時跑；開機後會補跑一次。

**按「上朝批閱」沒反應？**
第一次瀏覽器會問要不要開啟外部程式，選允許。還是不行就用桌面的「批閱奏摺」。

**可以多於五位大臣嗎？**
目前網頁版位子固定五個。純文字用的話，在 `官員/` 加設定檔、在規章加一行就行。

**AI 說錯了我的進度怎麼辦？**
直接糾正它（「報價單還沒交」），它會改帳本。帳本是純文字，你也可以自己改。

**大臣立繪可以拿去用嗎？**
立繪與背景是本專案作者用 AI 生成的，隨專案以相同授權釋出。

---

## 授權

MIT。見 [LICENSE](LICENSE)。

---

## English

**朕知道了 (Zhèn zhīdào le — "Noted. — The Emperor", the reply Qing emperors wrote on memorials)** turns your daily planning into an imperial court session. Five AI ministers — each with a personality and a portfolio (schedule, main work, learning, side projects, news) — read your plain-text ledgers every morning and present a *memorial*: today's three priorities, upcoming deadlines, and at most three decisions that need you. The memorial opens as a visual-novel-style web page; click a minister to hear the report, then reply in one line.

- Runs on your own AI: Claude Code (subscription or Anthropic API key) or OpenAI Codex CLI (ChatGPT login or OpenAI API key).
- Everything is local Markdown. Rename the ministers, change how they address you, rewrite their personalities, swap the portraits.
- Token-thrifty: a launcher bundles all context into one file so the model reads once; a full morning session measured 17,489 tokens on Codex CLI.
- Windows installer included (`安裝.cmd`). On macOS/Linux, `cd 朝堂 && claude "上朝"` works without the launcher and web view.

The prompts and UI are in Traditional Chinese. Translations are welcome.
