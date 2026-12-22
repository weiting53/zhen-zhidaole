<p align="center"><img src="docs/icon.png" width="96" alt="Zhen Zhidao Le"></p>

<h1 align="center">朕知道了 · Noted, by the Emperor</h1>

<p align="center"><b>Every morning, five AI ministers present your to-do list as an imperial memorial.<br>You reply with one line.</b></p>

<p align="center">
  <a href="README.md">繁體中文</a> ｜ <b>English</b> ｜ <a href="https://weiting53.github.io/zhen-zhidaole/docs/demo.html">Live demo</a> ｜ <a href="docs/guide.en.md">Full guide</a>
</p>

![Demo: court opens, a minister reports, decisions awaiting the emperor](docs/demo.gif)

You are the emperor. Five AI ministers read the ledgers on your computer, pick today's three priorities, and write a memorial. Click a minister to hear the report, then answer in one line.

*朕知道了 (Zhèn zhīdào le) means "We, the Emperor, have noted it", the reply Qing emperors wrote on their officials' reports.*

## Features

- 🎭 **Your cast.** Rename the ministers, change titles, personalities and portraits.
- 🔑 **Your AI.** A Claude or ChatGPT account, or your own API key.
- 🪙 **Token-thrifty.** A full morning session measured 17,489 tokens.
- 📁 **Your files.** Everything is plain text in a folder on your desktop.

> The ministers speak Traditional Chinese by default, and the installer and web UI are in Chinese. You can ask them to switch to English (experimental).

## Install

Requires Windows 10/11.

1. Click the green **Code → Download ZIP** button and extract it.
2. Double-click **`安裝.cmd`** and follow the prompts.
3. Double-click **上朝** on your desktop. The Grand Secretary asks a few questions to set things up.

## How it works

Click 上朝 in the morning and the memorial opens. Click a minister holding a jade slip to hear the report:

![The Chancellor reports today's three priorities](docs/screenshot-minister.jpg)

Then click 上朝批閱 (Review): approve (准) or deny (駁), tick what you finished, leave a note, and send. The Grand Secretary files it into the ledgers in the background. You can also switch to typing for a longer talk.

![Review panel: approve, deny, tick, note](docs/screenshot-review.jpg)

## Make it your court

Just tell the Grand Secretary: "Call me Captain", "Rename the Chancellor", "Put the Tutor on leave".

![Custom cast: a starship crew of four](docs/screenshot-custom.jpg)

## Docs

- [What each minister does](docs/guide.en.md#the-five-ministers)
- [Customizing the cast and portraits](docs/guide.en.md#make-it-your-court)
- [Install details and first run](docs/guide.en.md#install)
- [Connecting your AI, models, where the API key lives](docs/guide.en.md#connect-your-ai)
- [How it saves tokens](docs/guide.en.md#how-it-saves-tokens)
- [FAQ](docs/guide.en.md#faq)

## Status

- The installer and web view are Windows-only. On macOS/Linux the text version works by hand.
- Tested end to end on Codex CLI. The launcher has not yet been tested on Claude Code.
- Issues and PRs welcome, especially macOS/Linux scripts and an English UI.

## License

[MIT](LICENSE)
