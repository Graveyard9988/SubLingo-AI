# SubLingo AI

[Android and Windows builds](https://github.com/Graveyard9988/SubLingo-AI/actions/workflows/build.yml) · [Flutter source](sublingo) · [Original Node.js application](#-subtitle-translator)

## راهنمای نسخهٔ آزمایشی فارسی

برای دریافت برنامه از بخش Actions اجرای موفق را باز کنید. در Artifacts بستهٔ SubLingo-Linux حاوی APK اندروید است و بستهٔ SubLingo-Windows نصب‌کننده و فایل قابل‌حمل ویندوز را دارد. نسخهٔ قابل‌حمل را کامل از حالت فشرده خارج کنید و سپس sublingo.exe را اجرا کنید. این ساخت‌ها برای آزمایش هستند. امضای آزمایشی اندروید ممکن است بین ساخت‌ها تغییر کند، پس پیش از حذف نسخهٔ قبلی از ترجمه‌ها خروجی بگیرید.

1. فایل SRT یا VTT را باز کنید. برای استخراج از فیلم به «ویرایش و خروجی» بروید و «استخراج MKV / MP4» را بزنید.
2. در بخش Gemini کلید شخصی خود را با «بررسی و افزودن» وارد کنید. برای چند کلید این مرحله را تکرار کنید. بررسی، فهرست مدل‌ها را درخواست می‌کند و سهمیه یا مجوز ترجمه را تضمین نمی‌کند.
3. مدل متنی را انتخاب کنید یا شناسهٔ آن را بنویسید. «بازبین» و «جایگزین» اختیاری‌اند. بازبینی درخواست دیگری به گوگل می‌فرستد و می‌تواند هزینه را افزایش دهد. هزینه با نرخ‌های واردشده تخمین زده می‌شود.
4. «ترجمه / ادامه» خطوط خالی و پیش‌نویس‌های در انتظار بازبینی را پردازش می‌کند. برای ترجمهٔ دوباره، خطوط دلخواه را علامت بزنید. تغییر مدل یا لحن، ترجمه‌های قبلی را خودکار پاک نمی‌کند.
5. برای ادامهٔ یک پروژه آن را از «تاریخچه» باز کنید و در صورت استفاده از کلید موقت آن را دوباره وارد کنید. ترجمهٔ پوشه پروژه‌ها را در تاریخچه نگه می‌دارد. هر خروجی را جداگانه با نام جدید ذخیره کنید.

### بازیابی و ویرایش در نسخهٔ ۰٫۲٫۱

- در ترجمهٔ دومرحله‌ای، برنامه پیش از درخواست بازبینی، پیش‌نویس را ذخیره می‌کند. پس از قطع اتصال، پروژه را از تاریخچه باز کنید، مدل بازبین را وارد کنید و بدون انتخاب خطوط «ترجمه / ادامه» را بزنید. انتخاب دستی خط، ترجمه را از ابتدا اجرا می‌کند.
- برای تقسیم یک خط ترجمه‌شده، متن و ترجمه باید هر دو حداقل دو واژه داشته باشند. برنامه آن‌ها را بر اساس تعداد واژه‌ها تقسیم می‌کند. تطابق معنایی دو نیمه را بازبینی کنید.
- هنگام جابه‌جایی زمان به قبل از صفر، شروع خط روی صفر قرار می‌گیرد و مدت نمایش حفظ می‌شود. در این حالت خطوط ابتدایی را از نظر هم‌پوشانی بررسی کنید.

### مدیریت کلید و ترجمهٔ زنده

- کلید تازه به‌صورت پیش‌فرض موقت است. کنار آن «ذخیره» را بزنید تا در اجرای بعدی هم در دسترس باشد. «تبدیل به موقت» نسخهٔ ذخیره‌شده را پاک می‌کند و کلید تا پایان نشست فعال می‌ماند.
- برای حذف از برنامه و دستگاه، روی سطل زبالهٔ همان کلید بزنید و حذف کلید ذخیره‌شده را تأیید کنید. این کار کلید را در حساب گوگل باطل نمی‌کند.
- روی آیکون میکروفون بالای صفحه بزنید. کلید و زبان مقصد را انتخاب کنید. اگر فقط متن را می‌خواهید، پخش صدا را خاموش کنید. با «شروع ترجمه» اجازهٔ دسترسی به میکروفون را بدهید. از هدفون استفاده کنید تا برنامه صدای ترجمه را دوباره دریافت نکند.
- این بخش برای میکروفون است. صداهای داخلی دستگاه و تماس‌ها را مستقیماً دریافت نمی‌کند. برای توقف از دکمهٔ «توقف» استفاده کنید. پنهان شدن برنامه یا خروج از صفحه نیز جلسه را متوقف می‌کند.
- برای ترجمهٔ زنده، دسترسی کلید به مدل Gemini Live Translate و اتصال اینترنت لازم است. خاموش کردن پخش فقط بلندگو را غیرفعال می‌کند و هزینهٔ تولید صوت را حذف نمی‌کند.

### Privacy and limits

The Flutter app sends subtitle text, instructions, protected names and optional drafts directly to Google. Keys are session-only by default. Saving uses flutter_secure_storage. Live mode sends microphone audio to Google and displays recent transcripts in memory without adding them to project history. History contains plaintext subtitle projects in the application support directory. A completed batch is saved locally. Interrupted requests may be billed again on retry. Foreground processing on Android requires the app process to remain alive.

The mobile and desktop port targets Persian. UTF-8 and BOM-marked UTF-16 are supported. ASS/SSA uses standard dialogue fields. LRC has no explicit end times. Converting between formats can discard positioning, styling and metadata. Video import reads the first supported UTF-8 SubRip track in MKV or tx3g track in non-fragmented MP4. Check synchronization for edited timelines. Bitmap subtitles and OCR are outside this preview.

### Build the Flutter app

Use Flutter 3.50.3 and a clean checkout. In Git Bash or Bash run the following from the repository root. The preparation step generates native runners and applies Android integration. Run it once per clean checkout.

```sh
cd sublingo
bash prepare.sh
flutter pub get
flutter analyze
flutter test
```

Run `flutter build apk --release` with the Android toolchain or `flutter build windows --release` on Windows with Visual Studio C++ tools. The [workflow](.github/workflows/build.yml) packages Windows with Inno Setup 6.

The original MIT-licensed translator remains available below. Its provider, encoding and language lists describe the Node.js version only.

---

# 🎬 Subtitle Translator

Translate subtitles with Claude, ChatGPT, Gemini, 26 other LLM services, DeepL and other machine translation, or a free engine that needs no key. Built with Hebrew in mind, works for any language pair.

- **Formats:** `.srt`, `.vtt`, `.ass`/`.ssa`, `.lrc`
- **Timing is never touched:** only dialogue text is sent to the engine; numbering, timestamps, styles and headers stay on your machine and are put back afterwards
- **Any encoding in:** UTF-8, UTF-16, the Windows code pages for Hebrew, Arabic, Russian, Greek, Turkish and Central and Western Europe, GBK, Big5, Shift-JIS and EUC-KR are detected (`--encoding` forces one). Output is always UTF-8
- **Zero dependencies:** Node.js 20.3+ and nothing else

![The browser page, first step: choosing the engine that translates](docs/screenshots/engine.png)

## Start

1. Install [Node.js](https://nodejs.org) 20.3 or newer.
2. Download this repository: the green **Code** button, then **Download ZIP** (and unzip it), or `git clone https://github.com/lidormalich/Claude-SRT-Subtitle-Translator.git`.
3. Start it:

| System | How to start |
|---|---|
| Windows | Double-click `start.bat` |
| macOS | Double-click `start.command`. If macOS blocks it, open Terminal in the folder and run `sh start.sh` |
| Linux | `./start.sh` |
| Any system, from a terminal | `npm start` |

It asks whether to work in the browser or here in the terminal, then guides you through the questions either way. `npm run ui` opens the browser page directly and `npm run cli` stays in the terminal, without asking.

From a terminal you can also skip the questions:

```bash
node bin/srt-translate.js movie.srt --to he                 # free Google engine, a few seconds
node bin/srt-translate.js movie.srt --to he -p anthropic    # Claude
node bin/srt-translate.js "D:\Shows\My Show" --to he        # every subtitle in a folder
```

Without `-p`, the engine is the `"provider"` in `config.json`, else Claude when a Claude key is set, else the free Google engine. Add `-p gtx` to stay free when you have a Claude key.

Output lands next to the input as `movie.he.srt`, the naming Plex, Jellyfin, Kodi and VLC pick up automatically. An English tag on the source (or the `--from` language's) is dropped, so `movie.en.srt` also becomes `movie.he.srt`. In a folder, earlier translations are not taken as sources, and when a title exists in several languages the untagged or English file is the one translated. Run `npm link` once if you prefer typing `srt-translate` from anywhere.

## Two ways to work: browser or terminal

Run the tool with no files and it asks first:

```text
How would you like to work?
  1. In the browser (recommended: a page that opens on this computer, easier to use)
  2. Here in the terminal
```

Both give the same result. The page takes you through eight steps:

1. **Engine:** a free one, or an AI model.
2. **API key:** only if the engine needs one and none is set yet.
3. **Model:** the provider's current models with their prices (AI engines only).
4. **Languages:** one or more to translate into, and the source language (detected unless you pick it).
5. **Files:** a subtitle file or a whole folder, with or without its sub-folders.
6. **About the title:** content type, a line about the characters, whether to read the whole title first, and where to keep the series notes (AI engines only).
7. **Output:** format, bilingual, right-to-left punctuation fix, and whether to redo files already translated.
8. **Translate:** progress for every file, then where each translation was saved, with a button to compare it with the original and edit it.

The terminal asks the main questions one after another: engine, key, languages, file or folder, content type and a line about the title, then the model and where to keep the series notes. The rest are flags there: the source language (`--from`), sub-folders (`-r`), reading the whole title first (`--no-analyze` to skip it), redoing finished files (`--force`), and the [output options](#output-options).

The browser page adds what a terminal cannot: engine cards with their key status, a searchable model list with an estimated cost per film, a folder browser, a preview of each translated file, a side-by-side comparison with the original where any line can be edited, and a button that opens the folder. It works in light and dark mode, on a narrow window, and with the keyboard alone.

<p>
  <img src="docs/screenshots/model.png" width="49%" alt="Model step: the provider's live model list with the price per million tokens and an estimated cost per film">
  <img src="docs/screenshots/about.png" width="49%" alt="About the title: content type, a line about the characters, and where to keep the series notes">
</p>
<p>
  <img src="docs/screenshots/preview.png" width="49%" alt="Done: three episodes translated from Spanish to English and saved next to the originals, with a preview of the first">
  <img src="docs/screenshots/review-dark.png" width="49%" alt="The last step in dark mode: every choice with a link to change it, then Translate">
</p>

On the page you can also drop files instead of choosing a folder; the translations are then downloaded rather than saved next to the originals.

### Compare and edit

When a file is done, **Compare and edit** opens the original and the translation side by side, one row per subtitle:

- **Time:** each subtitle's start and end. A ✓ means the translation has the same times; otherwise the translation's times are shown under the original's.
- **Lines to check:** these translations are marked:
  - empty ones;
  - full sentences with no letter of the target language's alphabet, which look untranslated (this check runs only when the two languages are written in different alphabets);
  - lines with letters from an alphabet that is in neither language.

  The top line counts them, and a checkbox shows only those rows. These are the same checks as `validate`.
- **Edit:** type into any translation. Edited rows are marked and each has an Undo link.
- **Download:** the original, the translation, or the translation with your edits. The edited file keeps the translation's name and format, so it can take its place. Only the subtitles you edited change; for ASS, the others keep their styling tags.

Edits are kept when you switch the page language. The page warns before you close it with edits you have not downloaded. Bilingual files have no comparison, since they already hold both languages.

![Compare and edit: every subtitle's time, the original and the translation side by side, one translation edited](docs/screenshots/compare.png)

The page is in English, Hebrew, Russian, Arabic, Spanish or French. It opens in your browser's language; the 🌐 menu at the top switches and remembers the choice. Hebrew and Arabic are laid out right to left. The terminal steps are in English.

The page runs on your own computer (`http://localhost:3210`, or the next free port): keep the terminal window open while you use it, and press Ctrl+C there to stop. It answers only its own page, so other websites cannot reach it, because it can read your subtitle folders and use the API keys on your machine. Keys typed on the page can be remembered in that browser; keys in `.env` work for both.

`srt-translate ui` (or `serve`) opens the page directly and `srt-translate cli` goes straight to the terminal steps. With `ui`, add `--no-open` to start the page without opening a browser, and `--port <n>` to choose the port. `-y` or a script run with no terminal never asks anything.

## Choosing an engine

| You want | Use | Needs |
|---|---|---|
| Free and instant | `-p gtx` (Google) or `-p edge` (Microsoft). Each is the other's automatic fallback | nothing |
| The most natural dialogue | `-p anthropic`, `-p openai`, `-p gemini` | that provider's API key |
| Good and cheap, whole seasons | `-p deepseek`, or `-p anthropic -m claude-haiku-5-5` | API key |
| One key for many models, some free | `-p openrouter`, `-p groq`, `-p cerebras`, `-p nvidia`, `-p github` | a key from a free account |

`srt-translate --list-providers` prints all of them with the environment variable each key is read from and the default model:

- **Free, no key:** `gtx`, `edge`
- **Machine translation:** `google`, `deepl`, `azure`, `qwen-mt`
- **LLMs:** `anthropic`, `openai`, `gemini`, `deepseek`, `mistral`, `grok`, `cohere`, `perplexity`, `qwen`, `moonshot`, `doubao`, `mimo`, `zhipu`, `minimax`, `stepfun`, `qianfan`, `hunyuan`, `yandex`
- **Gateways:** `openrouter`, `groq`, `cerebras`, `nvidia`, `github`, `siliconflow`, `opencode`, `atlascloud`, `together`, `fireworks`, `azureopenai`

Common names work too: `claude`, `chatgpt` or `gpt`, `xai`, `kimi`, `glm`, `ernie`, `bing` (Edge) and `microsoft` (Azure Translator). `-p <id>:<model>` names the model in the same breath, also in `--fallback`.

A few need one more setting: Azure OpenAI the address of your deployment (`AZURE_OPENAI_URL` or `--url`), YandexGPT your folder id (`YANDEX_FOLDER_ID`), and Azure Translator usually its region (`AZURE_TRANSLATOR_REGION`). A DeepL Free key (ending in `:fx`) goes to DeepL's free API by itself. `--url` also sends any other provider to a different address.

Machine translation is fast and free or cheap but reads flat. An LLM costs per token and understands the scene: who is speaking, to whom, and in what tone. That matters most in languages that mark gender, such as Hebrew.

**Grok and Groq are two different services.** `-p grok` is xAI's Grok: paid, with no standing free API tier at the time of writing (December 2026). `-p groq` is Groq, a fast host for open models with a free tier that needs no credit card and is capped by rate limits. If you are after a free LLM, use `groq`, `openrouter` (pick a model ending in `:free`), `cerebras`, `nvidia`, or a free-tier Gemini key.

Default model names go stale as providers release new ones, so you are asked which model to use (see [Choosing a model](#choosing-a-model)).

### API keys: you have to add one

Only `gtx` and `edge` work with no key. **Every other engine needs its own API key, including the ones with a free tier**: the free tier is free of charge, but you still sign up and create a key. Without it the tool stops and tells you which variable to set and where to get the key.

1. Create a key at the provider:

   | Provider | Variable | Get a key |
   |---|---|---|
   | Claude | `ANTHROPIC_API_KEY` | https://console.anthropic.com/settings/keys |
   | OpenAI (ChatGPT) | `OPENAI_API_KEY` | https://platform.openai.com/api-keys |
   | Gemini | `GEMINI_API_KEY` | https://aistudio.google.com/apikey |
   | DeepSeek | `DEEPSEEK_API_KEY` | https://platform.deepseek.com/api_keys |
   | Grok (xAI) | `XAI_API_KEY` | https://console.x.ai |
   | Groq | `GROQ_API_KEY` | https://console.groq.com/keys |
   | OpenRouter | `OPENROUTER_API_KEY` | https://openrouter.ai/keys |

   `srt-translate --list-providers` shows the variable for every other engine and marks the ones that still need a key.

2. Copy `.env.example` to `.env` (in the folder you run from, or next to the tool) and fill in what you use:

   ```ini
   ANTHROPIC_API_KEY=sk-ant-...
   OPENAI_API_KEY=sk-...
   ```

Keys are read from the environment, then `.env`, then `config.json`. Several keys separated by commas rotate automatically when one runs out of quota. `--api-key` works for a one-off, and the interactive menu and the web page ask for the key when it is missing. `config.json` and `.env` are in `.gitignore`.

For Claude you can also sign in with the Anthropic CLI instead of creating a key: `ant auth login`, then `export ANTHROPIC_AUTH_TOKEN=$(ant auth print-credentials --access-token)`.

### When an engine fails or refuses

```bash
srt-translate movie.srt --to he -p gemini --fallback openrouter,gtx
```

Each batch goes to the first engine; if it errors out, refuses the content, or returns unusable lines, only those lines go to the next one. Rate limits, timeouts and server errors are first retried up to four times, with growing waits. When no engine is left to try, a wrong key or model name stops the run with the provider's message, and a run in which nothing was translated writes no file. Without `--fallback`, `gtx` and `edge` fall back to each other, and other engines have no fallback.

### Choosing a model

You do not have to know model names. Run with `-p <provider>` and no `-m`, and the tool asks the provider which models it offers right now and lets you pick one, with the price of each:

```text
Which OpenAI (ChatGPT) model?
   1. gpt-6-luna     ~$0.1 in / $0.5 out per 1M tokens  (default)
   2. gpt-6.1-terra  ~$1 in / $5 out per 1M tokens
   ...
Model [1] (a number, or text to search):
```

It then offers to remember the choice for that provider (saved under `"models"` in `config.json`). `--choose-model` asks again, `--list-models -p <provider>` only prints the list, and `-m <name>` skips the question. The web page fills its model box the same way.

The live list needs the provider's key, because that is how a provider says which models your account can use. OpenRouter's list is public and needs no key. Without a key, or when a provider does not list its models (Perplexity, for one), you see that provider's current models from [models.dev](https://models.dev), a public list of every provider's models and prices, and a reminder to add a key. A short built-in list is the last resort, when neither can be read.

## What makes the LLM translation good

1. **Reads the whole title first.** One request learns the plot, the characters and their gender, and recurring names and terms. That brief goes into every later request, so names are spelled the same from start to finish and verbs agree with the speaker. It runs on files of 40 lines or more; skip it with `--no-analyze`.
2. **Translates scene by scene.** Batches are cut where the dialogue pauses, and each one is sent with the lines before it (with their translation) and after it.
3. **Cannot go out of sync.** Every line travels with an id. A line that comes back missing, merged, empty, still in the source language, or in the wrong alphabet is asked for again on its own; the rest of the batch is kept.
4. **Tells you what it could not do.** Lines that got no translation, and lines kept although they still look wrong, are listed by number. If any line got no translation, the exit code is 1.

Help it with what you know:

```bash
srt-translate s01/ --to he -p anthropic --genre series \
  --description "Police drama. Detective Sam Carter is a woman; her partner Riley is a man."
```

The content types are `movie` (the default), `series`, `documentary`, `animation`, `comedy` and `action`. `--instructions "Address the viewer formally"` adds a rule of your own; `--instructions @rules.txt` reads it from a file. `--batch-size` (30 subtitles per request), `--context` (8 earlier subtitles shown with each request) and `--concurrency` (3 requests at a time) tune the requests.

### Series notes: one file per series, in its own folder

What the tool learns about a title (character names and their gender, fixed terms, the tone) is kept in `subtitle-glossary.json` inside the folder the subtitles are in. Each series therefore has its own notes, for any target language, and every later episode or run reads them first, so names stay the same across the whole series.

- The first time you translate in a folder you are asked where to keep the notes: this folder, the parent folder (one file shared by all season folders of a show), another folder, or nowhere.
- When notes already exist, in the folder or its parent, you are asked whether to use them, start over, or ignore them for this run.
- The file is plain JSON. Edit it to fix a name once for the whole series; your entries always win over what the model suggests.
- `--glossary <folder or file>` points at notes kept elsewhere, `--no-glossary` turns them off, and `-y` answers every question with its default. When not run in a terminal nothing is asked: existing notes are used, and a folder with several episodes gets its notes file automatically.

## Output options

```bash
srt-translate movie.srt --to he,ru              # several languages in one run
srt-translate movie.srt --to he --bilingual     # movie.he.bilingual.ass, translation + original, styled
srt-translate movie.srt --to he --bilingual --bilingual-format srt
srt-translate movie.srt --to he --bilingual --original-first   # original above the translation
srt-translate movie.vtt --to he --format srt    # convert while translating
srt-translate movie.srt --to he --rtl-marks     # fixes misplaced punctuation on players with weak RTL support
srt-translate movie.srt --to he -o translated/  # write into another folder
srt-translate movie.srt --extract               # dialogue as plain text (movie.txt), no translation
```

A line longer than 42 characters is re-wrapped into two balanced lines (`--max-line-length` sets the limit, `--no-wrap` turns this off); lines with dialogue dashes are left as they are. Position tags such as `{\an8}`, italics, dialogue dashes and ♪ are preserved. An `.ssa` file is written as `.ass`.

## Cost, resuming, checking

```bash
srt-translate season1/ --to he -p anthropic --dry-run    # counts and estimated cost; sends no subtitle text
```

Token use and cost are printed after every file. Prices are looked up automatically, in USD per million tokens, from two public lists that need no key: [models.dev](https://models.dev) and OpenRouter's model list. Both are fetched again once a day, so new models and new prices show up without updating the tool:

- **Every provider in models.dev** (Claude, OpenAI, Gemini, DeepSeek, Mistral, Grok, Qwen, Groq, Cerebras, Together, Fireworks, and most others): that provider's own price for that model. A price of 0 there is not taken as free, since models.dev also writes 0 for prices it does not know yet.
- **Otherwise, first-party providers:** OpenRouter's price for the model. For open models it is the cheapest host OpenRouter uses, which may not be the provider's own price.
- **OpenRouter:** its own list is what it bills, so its prices are exact.
- **Without the lists** (offline, or `SRT_TRANSLATE_OFFLINE=1` with nothing saved yet): Claude prices come from the built-in table; others show as unknown.
- **Free engines and models whose name ends in `:free` or `-free`:** free.
- **Not in either list** (Yandex, Baidu, GitHub Models, AtlasCloud, Azure OpenAI deployments), or listed only at 0 (Nvidia): unknown rather than a guess.

Prices from the lists are shown with a `~` because they are estimates: a provider can bill differently (DeepSeek, for one, charges more at peak hours). Claude prices that match the tool's built-in table have no `~`. To override any of them, add the real price under `"pricing"` in `config.json`. Set `SRT_TRANSLATE_OFFLINE=1` to never fetch the lists. The token counts are always the provider's own numbers; your provider's dashboard is the final word on what you were billed. On Claude the shared instructions are cached between requests, and reasoning effort defaults to `low`, which is plenty for translation; `--effort medium` or `high` asks for more on the models that support it (Claude, OpenAI-compatible reasoning models, Gemini). `--temperature` is sent only when you set it, and never to Claude, whose current models reject it.

Each batch is saved as soon as it comes back. After Ctrl-C, a rate limit, or a crash, run the same command again and it continues where it stopped, paying only for what is still missing. The saved work is kept in `%LOCALAPPDATA%\srt-translate` on Windows and `~/.cache/srt-translate` elsewhere (`SRT_TRANSLATE_CACHE` moves it, `--no-cache` skips it). Files whose output already exists, or that are already in the target language, are skipped unless you pass `--force`.

Check or repair any translated file, including ones made by other tools:

```bash
srt-translate validate movie.srt movie.he.srt --to he          # timing drift, missing or untranslated lines, wrong script
srt-translate validate movie.srt movie.he.srt --to he --fix -p anthropic   # re-translate only the bad lines
```

`--fix` needs both files to have the same number of subtitles. It takes the timing from the source and keeps the previous translation as `movie.he.srt.bak`.

## config.json

```json
{
  "ANTHROPIC_API_KEY": "sk-ant-...",
  "provider": "anthropic",
  "model": "claude-sonnet-5-5",
  "models": {"openai": "gpt-6-luna"},
  "to": "he",
  "genre": "movie",
  "fallback": ["gtx"],
  "pricing": {"my-model": [0.5, 1.5]}
}
```

It is read from the folder you run from and from the tool's own folder; the first wins, and `--config <file>` uses another file. Flags on the command line win over it. Every setting is optional:

| Setting | Same as |
|---|---|
| `provider`, `model` | `-p`, `-m` |
| `models` | the model remembered for each provider |
| `url`, `effort`, `fallback` | `--url`, `--effort`, `--fallback` (a list) |
| `to`, `from` | `--to` (a code, or a list such as `["he", "ru"]`), `--from` |
| `genre`, `description`, `instructions` | `--genre`, `--description`, `--instructions` |
| `analyze` | `false` is `--no-analyze` |
| `glossary` | `--glossary` (a folder or file), or `false` for `--no-glossary` |
| `batchSize`, `context`, `concurrency` | `--batch-size`, `--context`, `--concurrency` |
| `maxLineLength`, `rtlMarks` | `--max-line-length`, `--rtl-marks` |
| `pricing` | your own prices, `{"model": [input, output]}` in USD per million tokens |
| `ANTHROPIC_API_KEY` and any other key | the key, under its variable name |

The browser page takes `provider`, `models`, `to`, `from`, `genre`, `pricing` and the keys from it; everything else is chosen on the page.

## All options

`srt-translate --help` prints every option with its default. Those not shown above:

| Option | Does |
|---|---|
| `-i, --input <path>` | a file or folder, like a bare argument (repeatable) |
| `--encoding <name>` | read the input in this encoding instead of detecting it |
| `--log-raw <file>` | append every raw model response to a file, for debugging |
| `--list-languages` | the language codes and names; any other code is passed to the engine as it is |
| `-y, --yes` | ask nothing and take the defaults, as when not run in a terminal |
| `-h, --help`, `-v, --version` | help, version |

Language names work as well as codes (`--to hebrew`, `--to iw`). Exit codes: 0 done, 1 some lines or files failed, 2 wrong usage, 130 cancelled.

Environment variables besides the keys: `SRT_TRANSLATE_OFFLINE=1` never fetches the public model and price lists, `SRT_TRANSLATE_CACHE` moves the saved work, `SRT_TRANSLATE_INTERACTIVE=1` asks the questions even without a terminal (answers can be piped in), and `NO_COLOR` turns off colours.

## Use as a library

```js
const {translateFile, createProvider, loadConfig} = require('./src');

(async () => {
  const {env} = loadConfig();
  const chain = [createProvider('openai', {env}), createProvider('gtx')];
  const result = await translateFile('movie.srt', {to: ['he'], chain, genre: 'movie'});
  console.log(result.written, result.reports);
})();
```

`require('./src')` also gives `translateContent` (a subtitle held in memory), `collectInputs`, `translateTexts`, `analyze`, `listProviders`, `listModels`, `findPrice`, `formats` (parse, write, convert), `decodeBuffer`, `validateDocs` and `series` (the notes files).

`node translator.js` and its `translateFile(apiKey, path, context)` / `translateFolder(...)` exports still work as in v3 (Claude, to Hebrew).

## Upgrading from v3

- Output is `movie.he.srt` instead of `movie.HEBREW.srt`. Old outputs such as `movie.HEBREW.srt` are recognised in a folder and not taken as sources.
- The standard / optimized / AUTO modes are gone: choose the model directly with `-p` and `-m`.
- A v3 `config.json` or `translator_config.json` still works: `api_key` is the Claude key, `target_language` is `to`, and `mode` is ignored.
- `translator-optimized.js` was removed. It called a model that does not exist and dropped short and repeated subtitles from the output.
- Node.js 20.3 or newer is required.

## Development

```bash
npm test     # 43 tests, no network
```

The tests cover the parsers, encodings, validation, the pipeline against misbehaving fake models, price lookup, series notes, the browser-or-terminal question, the page's texts in every language, and the real command line and browser page's server run end to end against a fake provider on localhost.

### What has been checked against real services

| Checked live (December 2026) | Not checked |
|---|---|
| `gtx` and `edge` translating to Hebrew, Russian and Arabic | Real translations through Claude, OpenAI, Gemini or any other keyed provider: they are tested against a fake server only |
| SRT, VTT, ASS and LRC round trips, bilingual output, conversion, `validate --fix`, Windows-1255 input | The page opening your browser by itself: checked with `--no-open` only |
| OpenRouter's public model and price list, and models.dev's: lists and prices for Groq, Cerebras, Together, DeepSeek, Perplexity and Claude with no key | |
| The browser page in Edge: every step, a wrong key flagged on the model step, a real run that saved two episodes, light and dark mode, phone width | The page at phone width in Hebrew and Arabic |
| Every step of the page in all six page languages: no errors and no missing texts | |
| Every provider's endpoint answers and rejects an invalid key, except `github`, whose reply to an invalid key was not conclusive | The keyed machine-translation services (DeepL, Google Cloud, Azure) |

If a provider rejects a request, the run stops with the provider's own message; please open an issue with it.

### Layout

| Path | What it holds |
|---|---|
| `start.bat`, `start.command`, `start.sh` | the double-click starters for Windows, macOS and Linux |
| `bin/srt-translate.js` | the command; checks the Node.js version, then runs `src/cli.js` |
| `translator.js` | the v3 entry point and exports, kept for old scripts |
| `src/cli.js` | options, the terminal questions, progress and the summary |
| `src/server.js` | the local server behind the browser page, and the comparison of a translation with its original |
| `web/index.html`, `web/i18n.js` | the page, and its texts in every page language |
| `src/translate.js` | files and folders: what to translate, output names, writing |
| `src/pipeline.js` | batching, context, retries, fallback and the read-the-whole-title pass |
| `src/prompt.js` | the instructions sent to the model and reading its reply |
| `src/validate.js` | checks on each translated line, re-wrapping, RTL marks, `validate` |
| `src/formats.js`, `src/encoding.js` | reading and writing SRT, VTT, ASS and LRC; detecting the encoding |
| `src/providers/` | the engine list (`registry.js`), LLM calls (`llm.js`), machine translation (`mt.js`) |
| `src/models.js`, `src/cost.js` | live model lists, prices and cost |
| `src/series.js` | the series notes files |
| `src/config.js`, `src/cache.js` | keys and settings; the saved work that makes resuming possible |
| `src/languages.js`, `src/http.js`, `src/index.js` | language codes and scripts; requests and retries; the library exports |
| `test/` | the tests; `test/i18n.test.js` checks that each page language has every text with the same placeholders |
| `docs/screenshots/` | the pictures in this README |
| `.env.example` | a template for your keys |

To add a provider, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits and license

The free engines' protocols and much of the provider list were learned from [rockbenben/subtitle-translator](https://github.com/rockbenben/subtitle-translator) (MIT). This project is MIT licensed.
