# wyoming-tinyasr

![TinyASR for Home Assistant: local speech-to-text on CPU](docs/banner.png)

Polish (also Czech and Slovak) speech-to-text for Home Assistant: [TinyASR](https://github.com/dkaraush/tinyasr)
served over the [Wyoming](https://github.com/OHF-Voice/wyoming) protocol. CPU only.

This is the `test-ha-app` branch of the dosdroid fork, for testing the Home Assistant app before it goes to
[the original project](https://github.com/jarekmor/TinyASR_HomeAssistant). The app is called **TinyASR (test)** here.

## What you need

- **Home Assistant**, and a 64-bit Intel or AMD machine to run TinyASR on. No graphics card.
- **Something to speak to:** the Home Assistant app on your phone, a Home Assistant Voice Preview Edition, or another
  voice satellite, such as an ESP32 board with ESPHome. Google Home and Nest speakers don't work as microphones here:
  they send what they hear only to Google. Home Assistant can still play sound on them.
- **For spoken answers,** a text-to-speech engine, such as Piper. TinyASR only turns speech into text.

## Install

There are two ways: as a Home Assistant app (add-on), with everything set in the UI, or with
[Docker Compose](#run-with-docker-compose) if your Home Assistant has no apps (Home Assistant Container) or you want
the server on another machine.

### Home Assistant app

For Home Assistant OS, on a 64-bit Intel or AMD machine. 64-bit ARM (such as Raspberry Pi 4 and 5) is experimental: the
app is built for it, but nobody has confirmed yet that it works there.

1. Add this repository to Home Assistant:

   [![Add this repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fdosdroid%2FTinyASR_HomeAssistant%23test-ha-app)

   Or by hand: Settings → Apps → App store → ⋮ → Repositories, and add
   `https://github.com/dosdroid/TinyASR_HomeAssistant#test-ha-app`. Keep `#test-ha-app`: the fork's `main` branch has
   no app.
2. In the app store, open **TinyASR (test)** and click **Install**.
3. For Polish, Czech or Slovak, go on to the next step. For another language, choose its model under **Configuration**:
   there are 38, for 75 languages ([list](tinyasr/DOCS.md#models)).
4. Click **Start**. The first start downloads the model (30 to 40 MB); afterwards the app works offline.
5. Settings → Devices & services: Home Assistant has discovered **TinyASR (test)**. Click **Add**.
6. Settings → Voice assistants → your assistant: choose your language, and **tinyasr** as speech-to-text.

Home Assistant shows an update only when the version number changes. A test build published under the same version
needs the app uninstalled and installed again. All options are described in the
[app's documentation](tinyasr/DOCS.md).

## Run with Docker Compose

On a machine Home Assistant can reach (or the one it runs on), with Git and Docker Compose:

    git clone -b test-ha-app https://github.com/dosdroid/TinyASR_HomeAssistant.git
    cd TinyASR_HomeAssistant
    docker compose up -d --build
    docker compose logs -f

The build downloads TinyASR and its Polish model from a fixed commit; afterwards the server works offline.

In Home Assistant:

1. Settings → Devices & services → Add integration → **Wyoming Protocol**: the machine's IP, port `10300`.
   (Home Assistant on the same machine with `network_mode: host`: use `127.0.0.1`, and bind the port to it in
   `compose.yaml`.)
2. Settings → Voice assistants → your assistant: language Polish, Speech-to-text **tinyasr**.

Wyoming has no password or encryption: don't expose port 10300 to the internet.

To update, run `git pull` and `docker compose up -d --build` in the same folder. If you have changed `phrases.txt`
or `compose.yaml`, `git stash` before and `git stash pop` after `git pull` keeps your changes.

## Check that it works

Say something to your assistant, then look at the log: the app's **Log** tab, or `docker compose logs -f`.

    listening on 0.0.0.0:10300; languages: pl, cs, sk; default: pl; threads: 4; beam: 4; phrases: 2
    pl: 4.6 s of audio in 686 ms

The first line means that the server is ready. After that there is one line for each time you speak: here, 4.6 seconds
of Polish took about 0.7 seconds to recognise. To see the text too, turn on **Debug log** in the app, or add
`"--debug"` to `command:` in `compose.yaml` and run `docker compose up -d`. Turn it off afterwards: the log then holds
everything that was said.

## Troubleshooting

**Home Assistant can't connect (Docker Compose).** Check that the server runs (`docker compose ps`), that you gave the
address of the machine it runs on, and that the machine's firewall lets Home Assistant reach port 10300. Home Assistant
doesn't discover this version by itself; add it by hand, as described above.

**The server stops, or keeps restarting, right after starting.** The log says why. The most common reasons:

- `language "en" is not supported, only: pl, cs, sk`: the language and the model don't go together. Change one of them.
- `The download failed` (app): the first start with a model needs internet access.

**You can't choose tinyasr or your language in the assistant.** The model doesn't have that language, or Home Assistant
still has the old list: reload the TinyASR entry under Wyoming Protocol.

**No new line in the log when you speak.** The sound doesn't reach the server. Check that **tinyasr** is the
speech-to-text of the assistant you are using, and that the microphone works.

**Words are misheard.** Turn on the debug log to see the text. Add names that are often wrong to the phrases
([app](tinyasr/DOCS.md#phrases), or `phrases.txt` and then `docker compose restart`), and speak closer to the
microphone.

**The text is right, but nothing happens.** Then speech recognition did its part, and Home Assistant didn't match the
sentence. Check the device's name, that it is exposed to the assistant, and give it aliases.

**It is slow.** Set the threads to the number of fast cores, not more. A lower beam size is faster, but less accurate.

## Speed and accuracy

Measured in Polish, with the default settings:

| CPU | a short command (about 3 s of audio) |
|---|---|
| Intel Celeron J4105 | 0.5 to 0.7 s |
| AMD Ryzen 7 7800X3D | about 0.05 s |

- 40 recordings of people reading sentences ([FLEURS](https://huggingface.co/datasets/google/fleurs)): 6.8% of the
  words were wrong.
- 16 smart home commands, spoken by a synthetic voice: 14 were exactly right.

These are small tests, in good recording conditions. Expect more mistakes with noise or a distant microphone, and other
results in other languages.

## Language

This and the next sections are about Docker Compose; the app has these settings in its UI.

**Czech or Slovak:** the default model already has them. Choose the language in Home Assistant, under Settings → Voice
assistants → your assistant. The server follows it.

**Any other language** needs another model:

1. In `compose.yaml`, replace `build: .` with the model, and set the language in `command:`. For English:

   ```yaml
   services:
     tinyasr:
       build:
         context: .
         args:
           MODEL: en-es-it-pt
       # ...
       command: ["--language", "en", "--phrases", "/phrases.txt"]
   ```

2. In `phrases.txt`, replace the Polish words with ones in your language, or remove them.
3. Run `docker compose up -d --build`.
4. In Home Assistant, reload the TinyASR entry under Wyoming Protocol, then choose the language in your assistant.

| `MODEL` | languages |
|---|---|
| `pl-cs-sk` (default) | Polish, Czech, Slovak |
| `en-es-it-pt` | English, Spanish, Italian, Portuguese |
| `fr-de` | French, German |
| `en-ru-uk` | English, Russian, Ukrainian |
| `nl-sv-no-da-is-af` | Dutch, Swedish, Norwegian, Danish, Icelandic, Afrikaans |
| `hu-fi-et` | Hungarian, Finnish, Estonian |
| `lt-lv` | Lithuanian, Latvian |

More are in [TinyASR's `models/`](https://github.com/dkaraush/tinyasr/tree/main/models); leave out `.tzf.gz`. One server
runs one model: for languages from two models, run two servers on different ports. This project is tested mainly in
Polish.

## Hardware

One image for every 64-bit Intel and AMD CPU: TinyASR checks the CPU when it starts and uses the fastest code it has
for it (AVX-512, AVX2, AVX or SSSE3). There is nothing to choose when building. Very old CPUs without SSSE3 (AMD
Athlon 64, Phenom II) work too, but several times slower.

The SSSE3 code, for CPUs without AVX such as Celeron J and N models, is our addition: `patches/sse.patch`, applied to
TinyASR during the build.

## Settings

In `command:` in `compose.yaml`; apply with `docker compose up -d`.

| option | default | |
|---|---|---|
| `--language` | the model's first | used when the client names none |
| `--threads` | 4 | CPU threads; at most the number of fast cores |
| `--beam` | 4 | 1 is fastest, 4 most accurate |
| `--phrases` | | file with names to favour (`phrases.txt`) |
| `--debug` | off | log what was said |

Newer TinyASR: change `TINYASR_REV` in the `Dockerfile` (if the build then stops at `git apply`, the patch needs
updating; if it stops at the list of models, update `model:` in `tinyasr/config.yaml`).

## Development

    # TinyASR at the commit the Dockerfile uses, with our patch
    git clone --filter=blob:none --no-checkout https://github.com/dkaraush/tinyasr.git vendor/tinyasr
    git -C vendor/tinyasr sparse-checkout set src include
    git -C vendor/tinyasr checkout "$(sed -n 's/^ARG TINYASR_REV=//p' Dockerfile)"
    git -C vendor/tinyasr apply ../../patches/sse.patch
    cargo test --release

    # end to end, against a running server
    python3 tests/fetch_audio.py testdata
    uv run --no-project --with piper-tts --with numpy tests/make_commands.py testdata/voice/gosia.onnx testdata/commands
    uv run --no-project --with wyoming --with numpy tests/test_server.py 127.0.0.1 10300 testdata --show

    # two versions side by side, on ports 10300 and 10301
    uv run --no-project --with wyoming tests/compare.py 127.0.0.1 10300 10301 testdata

The Home Assistant app is in `tinyasr/`; its image is the `homeassistant` target of the `Dockerfile`. On this
branch, every push to `test-ha-app` makes `.github/workflows/app.yaml` build the image and publish it as
`ghcr.io/dosdroid/tinyasr-homeassistant`, under the version in `tinyasr/config.yaml`; tags publish nothing. A push
without a new version replaces the published image.

For a new version, set it in `Cargo.toml`, `Cargo.lock`, `compose.yaml` and `tinyasr/config.yaml`, and add it to
`tinyasr/CHANGELOG.md`.

## Thanks

To [dosdroid](https://github.com/dosdroid), who built the Home Assistant app.

## Licence

GPL-3.0-or-later, as TinyASR and its models. Voice activity detection: Silero VAD (MIT).
