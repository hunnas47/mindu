# Mindu

**Offline voice typing for Linux, in Malayalam and English, with 72 more languages to try.**
No cloud. No GPU. Nothing left running in the background.

*Mindu* (മിണ്ടൂ) is Malayalam for "speak up". Press a key, talk, and the words appear in whatever window you are in,
while you are still talking.

![A Malayalam sentence appearing in Google Docs as it is spoken](assets/demo-ml.gif)

*Malayalam: "You can use this tool to speak Malayalam very easily, even without the help of the internet."*

![English sentences appearing in Google Docs as they are spoken](assets/demo-en.gif)

*Both recorded on a 2-core Celeron laptop, at normal speed.*

- **Works on old laptops.** It was built on a 2-core Celeron 3867U without AVX.
- **Private.** Your voice never leaves the computer. The internet is only used once, to download a language.
- **Small.** One program, plus 30 to 40 MB to download per group of languages.
- **Not a background app.** The shortcut starts it, and it exits when you stop.
- **Knows your words.** Add names and terms it should listen for.

## Install

You need 64-bit x86 Linux and an **X11** session. Wayland is not supported yet.

**Debian, Ubuntu, Mint** (22.04, 12, 21 or newer): download
[mindu_amd64.deb](https://github.com/hunnas47/mindu/releases/latest/download/mindu_amd64.deb), then

```sh
sudo apt install ./mindu_amd64.deb
mindu setup
```

**Other distributions:** this installs into `~/.local/bin` without root, and starts the setup. It says if a tool is missing.

```sh
curl -fsSL https://raw.githubusercontent.com/hunnas47/mindu/main/install.sh | sh
```

`mindu setup` asks which languages you want and downloads them. On i3 it offers to add the shortcut. On other desktops,
add one in the keyboard settings that runs `mindu`.

<details>
<summary>Build from source</summary>

With a recent [Rust](https://rustup.rs), and `parec`, `xdotool`, `notify-send` and `curl` installed:

```sh
git clone https://github.com/hunnas47/mindu
cd mindu
cargo build --release
install -Dm755 target/release/mindu ~/.local/bin/mindu
mindu setup
```

</details>

<details>
<summary>Uninstall</summary>

`sudo apt remove mindu`, or delete `~/.local/bin/mindu`. The languages and settings are in `~/.local/share/mindu`.
Remove the shortcut from your desktop's settings or i3 config.

</details>

## Use

| | |
|---|---|
| `mindu` | start; again to stop. Put this on a shortcut, such as Ctrl+Space |
| `mindu lang next` | switch between your languages |
| `mindu cancel` | stop without typing the rest |
| `mindu add Kozhikode` | listen for a word, name or phrase (up to 64) |
| `mindu words`, `mindu remove Kozhikode` | see and change that list |
| `mindu setup hi ta` | add languages |
| `mindu doctor` | check what is missing |

Leave the cursor where it is until it finishes: Mindu corrects its own words with Backspace. It never presses Enter.
After a minute without words it stops by itself.

### A dot in the i3 bar

Without a bar, a notification shows that it is listening. For i3blocks, add this to `~/.config/i3blocks/config`:

```ini
[mindu]
command=~/.local/bin/mindu status
interval=once
signal=3
markup=pango
```

## Languages

Malayalam, Tamil, Telugu, Kannada, Hindi, Marathi, Urdu, Bengali, Gujarati, Punjabi, Odia, Assamese, Sinhala, English,
and 60 others. `mindu setup` lists them all.

How well a language works depends on its model; tinyasr publishes
[error rates for each](https://dkaraush.github.io/tinyasr/benchmark.html). Expect to correct some words, more so in Tamil
or Telugu than in English.

**Tested so far:** English and Malayalam. The others use the same engine, but nobody has tried them in Mindu. If you
speak one, please [open an issue](https://github.com/hunnas47/mindu/issues) and tell how it went.

Languages in Latin and Indic scripts appear as you speak. Others are typed a sentence at a time.

## Limits

- X11 only, for now.
- Text appears a few seconds behind you on a slow computer, more so in Malayalam than in English.
- You pick the language beforehand. Malayalam also understands some English, but not reliably.

## How it works

`parec` records the microphone. [tinyasr](https://github.com/dkaraush/tinyasr) recognizes the sentence so far again and
again, and a word is typed once two passes in a row agree on it. When the sentence ends, a last pass corrects what
changed. Letters your keyboard lacks are typed by lending them to unused keys, which are given back at the end.

Mindu uses a copy of tinyasr with a few [changes](vendor/tinyasr/CHANGES.md), including faster code for processors
without AVX.

## License

[Apache 2.0](LICENSE). See [NOTICE](NOTICE) for the work it builds on.
