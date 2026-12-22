<p align="center"><img src="docs/icon.png" width="112" alt="Zhen Zhidao Le"></p>

<h1 align="center">朕知道了 · Noted, by the Emperor</h1>

<p align="center">
  <b>Every morning, five AI ministers present your to-do list as an imperial memorial.<br>You reply with one line.</b>
</p>

<p align="center">
  <a href="README.md">繁體中文</a> ｜ <b>English</b> ｜ <a href="https://weiting53.github.io/zhen-zhidaole/docs/demo.html">Live demo</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-b0302a" alt="MIT">
  <img src="https://img.shields.io/badge/platform-Windows-5b8fc7" alt="Windows">
  <img src="https://img.shields.io/badge/AI-Claude%20Code%20%7C%20Codex%20CLI-d9b45a" alt="Claude Code | Codex CLI">
</p>

![Demo: court opens, a minister reports, decisions awaiting the emperor](docs/demo.gif)

**朕知道了** (*Zhèn zhīdào le*, "We, the Emperor, have noted it") is what Qing emperors wrote on the reports their officials sent in. This project turns your daily planning into that ritual.

You are the emperor. Five AI ministers read the plain-text ledgers on your computer, pick today's three priorities, flag deadlines, and write a **memorial**. It opens as a visual-novel-style web page: click a minister to hear the report, then answer in one line.

- **A system, not a chatbot.** Five roles, each with its own portfolio and personality, run the same routine every day. Progress lives in Markdown ledgers.
- **Your court, your cast.** Rename the ministers, change their titles and personalities, swap the portraits, choose how they address you.
- **Bring your own AI.** Claude subscription, Anthropic API key, ChatGPT account, or OpenAI API key.
- **Token-thrifty.** A full morning session measured 17,489 tokens.
- **Local files.** Everything is Markdown in a folder on your desktop. Read it, edit it, back it up.

> **Language note.** The ministers speak Traditional Chinese by default, and the installer, prompts and web UI are in Chinese. You can tell the Grand Secretary to switch to English (experimental; see [FAQ](#faq)). A fully English UI is on the [wish list](#contributing).

## Quick start

Requires Windows 10/11 and one of the AI accounts above.

1. Click the green **Code → Download ZIP** button, then **extract** the ZIP.
2. Double-click **`安裝.cmd`** (the installer). Press Enter to accept defaults.
3. Double-click the new **上朝** ("Attend court") icon on your desktop. The Grand Secretary interviews you for about 10 minutes to set things up.

From then on, click 上朝 each morning. Full steps are under [Install](#install).

## A day at court

**Morning: the memorial arrives.** Ministers holding a jade slip have something to report. Click one and the lines play out; tables unroll as scrolls.

![The Chancellor reports today's three priorities](docs/screenshot-minister.jpg)

**At most three decisions a day.** Each question is asked once. If you don't answer, it is shelved instead of nagging you daily.

![Decisions awaiting the emperor](docs/screenshot-ask.jpg)

**You reply in one line.** Click 上朝批閱 ("Review") on the page and type. A translated example:

```text
Grand Secretary: Your Majesty, I have read today's memorial. Two matters need
                 your decision: first, if the factory sends no price today,
                 shall we draft the quote at last year's price plus 3%?
                 Second, shall we register only for the March expo?

You: 1 approved, 2 approved. Also, the quote is done. Note this: reconcile
     accounts with the accountant next Wednesday.

Grand Secretary: As you command.
                 - The Chancellor marked "Annual quote for Dacheng" as done.
                 - March expo registered in the ledger, deadline Jan 15.
                 - "Reconcile accounts" is assigned to the Chancellor.
                   Is there a hard deadline for it?

You: No, same day is fine. Court dismissed.

Grand Secretary: All ledgers are updated. Rest well, Your Majesty.
```

Phrases you will use (typed in Chinese by default):

- `上朝` (attend court): start today's session
- `記一下：…` (note this): add a task; the Grand Secretary routes it to the right minister
- `…做完了` (… is done): update progress
- `丞相，…` (Chancellor, …): talk to one minister directly
- `退朝` (court dismissed): write today's progress back to the ledgers

## The five ministers

- **Grand Secretary 首輔 · Chu Nianshi**: gentle and attentive. Hosts the session, plans the day, tracks family and personal matters, checks the computer.
- **Chancellor 丞相 · Shen Chao'an**: calm, few words. Owns your main work and deadlines, picks the day's three priorities, and says so plainly when something won't make it.
- **Imperial Tutor 國師 · Lin Yuzheng**: patient. Owns whatever you are learning and scales the daily dose to how busy you are.
- **General 將軍 · Song Zhizhou**: lively, full of ideas. Owns side projects and hobbies, nudges you to finish them, and stays quiet when work is heavy.
- **Inspector 刺史 · Jiang Yuanshu**: well-informed and evidence-minded. Searches the web twice a week for news you care about, with source links.

Rules baked in so it stays useful:

- When main work is heavy, the Tutor cuts the load and the General says one line.
- Anything that can't be verified is marked "unconfirmed". No making things up.
- Outward actions (sending email, posting, paying) always ask you first.

## Make it your court

![Custom cast: a starship crew of four](docs/screenshot-custom.jpg)

*Here the emperor is "Captain", the ministers are First Officer, Chief Engineer, Navigator and Comms Officer, and one seat is on leave.*

The easy way is to tell the Grand Secretary:

- "Call me Empress from now on."
- "Rename the Chancellor to Zhuge Liang and make him sharper-tongued."
- "Put the Tutor on leave."
- "Redo the enthronement." (full reset; old ledgers are kept)

<details>
<summary>Or edit the files yourself</summary>

Three places:

1. **`朝堂/首輔府/名冊.json`** (the roster): the single source of truth, also read by the web page.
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
   - `sovereign`, `self`: how ministers address you and refer to themselves
   - `rank`, `name`, `duty`: title, name, and the small line under the nameplate
   - `key`: the word in memorial headings that identifies this minister; change it with the title
   - `active`: `false` puts the minister on leave
   - `img`, `color`: portrait file and accent color
   - `scroll`, `none`: two fixed lines spoken on the web page
2. **`朝堂/官員/*.md`**: each minister's personality, duties, working rules and sample lines. The more specific, the more in-character.
3. **`朝堂/首輔府/朝堂素材/`**: portraits and background. See `說明.md` inside for how to replace them.

There are five seats (one host plus four). You can use fewer, not more.

</details>

## Install

You need **Windows 10 or 11** and one of:

- Claude Pro/Max subscription
- Anthropic API key
- Paid ChatGPT account
- OpenAI API key

Steps (about 5 minutes):

1. Click the green **Code → Download ZIP** button.
2. Right-click the ZIP → "Extract All". Don't run things from inside the ZIP.
3. Open the extracted folder and double-click **`安裝.cmd`**.
   - If SmartScreen says "Windows protected your PC", click "More info" → "Run anyway".
4. The installer does five things and asks before each (prompts are in Chinese; Enter accepts the default):
   1. Copies the 朝堂 ("court") folder to your desktop
   2. Installs Git if missing (Claude Code needs it on Windows)
   3. **Asks which AI to use** (1 = Claude subscription, 2 = Anthropic API key, 3 = ChatGPT login, 4 = OpenAI API key), installs the CLI if missing, and takes your key if you chose one
   4. Creates two desktop icons: 上朝 (attend court) and 批閱奏摺 (review the memorial)
   5. Offers a daily automatic morning session (default 08:30) and evening bookkeeping (default off)

With git:

```powershell
git clone https://github.com/weiting53/zhen-zhidaole.git
cd zhen-zhidaole
.\安裝.cmd
```

- **Update**: download again and re-run `安裝.cmd`. Only program files are replaced; your ledgers, memorials, roster and minister files are left alone.
- **Uninstall**: double-click `解除安裝.cmd`. Removes icons, scheduled tasks and stored API keys. The court folder on your desktop stays.

### First run: the enthronement

Double-click **上朝**. If you chose account login, you sign in first. Then the Grand Secretary asks one question at a time: how to address you and your family, what you do, your weekly fixed schedule, what's on your plate and when it's due, where your work files live, what you want to learn, side projects, and what news to watch. Say "跳過" (skip) to any of them.

## Connect your AI

Chosen at install. To change later, re-run the installer or edit `朝堂/首輔府/設定.json`:

```json
{
  "engine": "claude",
  "model": "",
  "morningModel": "sonnet",
  "eveningModel": "haiku",
  "env": {}
}
```

- `engine`: `claude` (Claude Code) or `codex` (OpenAI Codex CLI)
- `model`: model for interactive sessions; empty uses the tool's default
- `morningModel`, `eveningModel`: models for the unattended morning and evening runs. Evening is bookkeeping, so a cheap model is enough
- `env`: extra environment variables, e.g. `{"ANTHROPIC_BASE_URL": "https://..."}` for a gateway or compatible API

**Where the API key lives**: encrypted with Windows DPAPI (only your Windows account can decrypt it) under `%LOCALAPPDATA%\chaotang\keys\`. It is loaded only into the launcher's process. It is never written to the court folder and never set as a system-wide environment variable.

**What has been tested**:

- Codex CLI: the unattended morning session was run end to end. 64 seconds from launch to finished memorial.
- Claude Code: this system grew out of daily use on Claude Code, but this packaged launcher has not yet been run end to end on it. Please open an issue if something breaks.

Other folder-aware AI tools (Cursor, Gemini CLI, and so on) work too: open the 朝堂 folder and say 上朝. The rules are in `AGENTS.md`. You just don't get desktop icons or scheduling.

## How it saves tokens

Measured: one full unattended morning session (Codex CLI default model, a ledger with three tasks) used **17,489 tokens**. Longer ledgers cost more.

- **The dossier.** Before the model starts, a script merges the rules, routine, roster, active minister files, all ledgers and the latest memorial into a single file, along with today's date, free disk space and scheduler status. The model reads once. The file is deleted when the session ends.
- **The web page costs nothing.** Markdown-to-HTML is a plain script.
- **Per-run models.** Morning and evening runs can each use a cheaper model.
- **No sub-agents.** The whole session runs in one conversation.
- **Progress checks look at file names and timestamps only**, in at most three folders a day.
- **Web search is rationed.** Only the Inspector searches, on Mondays and Thursdays, three queries at most.
- **Ledgers are archived.** Items finished more than seven days ago move to `歸檔.md`, which sessions don't read.
- **Ministers on leave are not loaded.** The evening run is off by default.

<details>
<summary><b>What's in the folder</b></summary>

```text
朝堂/                           the court
├─ 上朝.cmd, 批閱奏摺.cmd        launchers behind the desktop icons
├─ 朝堂規章.md                   the charter: who is who, trigger phrases, shared rules
├─ CLAUDE.md, AGENTS.md         entry point for AI tools
├─ 官員/                         minister persona files
├─ 首輔府/                       Grand Secretary's office
│  ├─ 名冊.json                  roster: forms of address, titles, names, portraits
│  ├─ 設定.json                  which AI and which models
│  ├─ 登基.md                    first-run interview
│  ├─ 朝會流程.md                session routine and memorial format
│  ├─ 私務帳.md, 待問.md          personal ledger, pending questions
│  ├─ 朝堂.ps1                   launcher (builds the dossier, calls the AI)
│  ├─ 奏摺轉網頁.ps1, 奏摺樣板.html  memorial-to-web script and template
│  └─ 朝堂素材/                  portraits and background
├─ 丞相府/主線帳本.md             Chancellor: the one ledger for main work
├─ 國師府/修習總綱.md             Tutor: learning goals and progress
├─ 將軍府/專案總覽.md             General: side projects
├─ 刺史府/機會雷達.md             Inspector: topics to watch, items already reported
└─ 奏摺/                         one .md and one .html per day
```

Every rule is plain-language Markdown. To change the routine, edit the text.

</details>

<details>
<summary><b>Privacy and safety</b></summary>

- Ledgers and memorials stay on your computer. Whatever the AI reads is sent to the provider you chose (Anthropic or OpenAI) under their data policies.
- Unattended runs are locked down: read access to Desktop and Documents, write access only inside the court folder (Codex runs in its workspace-write sandbox).
- Interactive sessions use the AI tool's own permission prompts.
- The web page loads a font from Google Fonts. It works offline with a fallback font.

</details>

<details>
<summary><b>macOS / Linux</b></summary>

The installer, desktop icons, scheduling and web view are Windows-only for now. The core works by hand elsewhere:

```bash
git clone https://github.com/weiting53/zhen-zhidaole.git
cd zhen-zhidaole/朝堂
claude "上朝"      # or: codex "上朝"
```

You lose the dossier and the web page, but the enthronement, morning session, review and ledgers all work.

</details>

## FAQ

<details>
<summary>Can the ministers speak English?</summary>

Yes, experimentally. Tell the Grand Secretary "Please use English from now on." Conversation and memorial text switch language. Section headings in the memorial stay in Chinese because the web page uses them to tell ministers apart, and the buttons on the web page are still Chinese.
</details>

<details>
<summary>What does it cost?</summary>

With a subscription it uses your plan's quota. With an API key, a morning session measured about 17k tokens; the price depends on the model you pick, so check your provider's pricing page.
</details>

<details>
<summary>Does the automatic session run when the computer is off?</summary>

No. It runs once after the next startup.
</details>

<details>
<summary>The "上朝批閱" button does nothing.</summary>

The first time, your browser asks whether to open an external program. Allow it. If it still fails, use the 批閱奏摺 icon on the desktop.
</details>

<details>
<summary>The AI got my progress wrong.</summary>

Correct it in plain words and it fixes the ledger. The ledgers are text files, so you can also edit them yourself.
</details>

<details>
<summary>Can I have more than five ministers?</summary>

The web view has five seats. In text-only use, add a persona file under `官員/` and a row in the charter.
</details>

<details>
<summary>Can I reuse the portraits?</summary>

The portraits and background were AI-generated by the author and are released with the project under the same license.
</details>

## Contributing

Issues and PRs are welcome. Most wanted:

- Install and launcher scripts for macOS and Linux
- An English (or other language) web UI and prompt set
- Install reports from Claude Code users
- More cast presets (a wuxia sect, a starship crew, a startup stand-up…)

## License

MIT. See [LICENSE](LICENSE).
