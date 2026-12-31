# TinyASR

## Setup

1. Choose a model under **Configuration** (the default knows Polish, Czech and Slovak) and start the app. The first
   start downloads the model, so it needs internet access; after that the app works offline.
2. Settings → Devices & services: Home Assistant has discovered **TinyASR** as a Wyoming service. Add it.
3. Settings → Voice assistants → your assistant: choose the language, and **tinyasr** as speech-to-text.

After changing the model, restart the app and reload the TinyASR entry under Wyoming Protocol, so that Home Assistant
sees the new languages.

## Options

| option | default | |
|---|---|---|
| Model | `pl-cs-sk` | see below |
| Language | the model's first | used when Home Assistant names none; must be one of the chosen model's, see below |
| CPU threads | 4 | at most the number of fast cores |
| Beam size | 4 | 1 is fastest, 4 most accurate |
| Phrases | | words and names to favour: devices, rooms, scenes. Only add what is misheard, see below |
| Delete unused models | on | delete downloaded models that have not been in use for a while; never the current one |
| Days before deletion | 14 | counted from when the model was last in use; going back to a deleted model downloads it again |
| Debug log | off | log what was said |

If the app stops right after starting, look at its log: most likely the language is not one of the model's, or the
model could not be downloaded.

## Phrases

If names of devices, rooms or scenes are often misheard, add them under **Configuration** → **Phrases**, each as a
separate entry. Then save and restart the app. Or choose ⋮ → **Edit in YAML** and write them as a list:

```yaml
phrases:
  - włącz
  - wyłącz
  - lampa w salonie
```

The line in the log that starts with `listening on` ends with the number of phrases, here `phrases: 3`.

- Keep the list short, and only add what is misheard: TinyASR leans towards these words, so a long list can cause new
  mistakes.
- With a beam size of 1, phrases are ignored.
- To see what was understood, turn on **Debug log** for a while.

## Models

| model | languages |
|---|---|
| `am` | Amharic `am` |
| `ar` | Arabic: `ar`, or a dialect: `ar-EG`, `ar-Levantine`, `ar-Gulf`, `ar-IQ`, `ar-MA`, `ar-DZ`, `ar-TN`, `ar-LY`, `ar-SD`, `ar-YE`, `ar-MR` |
| `be` | Belarusian `be` |
| `bg-sr-hr-bs-sl-mk` | Bulgarian `bg`, Serbian `sr`, Serbian (Latin) `sr_latn`, Croatian `hr`, Bosnian `bs`, Slovenian `sl`, Macedonian `mk` |
| `bn` | Bengali `bn` |
| `el` | Greek `el` |
| `en-es-it-pt` | English `en`, Spanish `es`, Italian `it`, Portuguese `pt` |
| `en-fa` | English `en`, Persian `fa` |
| `en-km` | English `en`, Khmer `km` |
| `en-ru-uk` | English `en`, Russian `ru`, Ukrainian `uk` |
| `fa` | Persian `fa` |
| `fr-de` | French `fr`, German `de` |
| `gu-bn-pa-si-or-as` | Gujarati `gu`, Bengali `bn`, Punjabi `pa`, Sinhala `si`, Odia `or`, Assamese `as` |
| `he` | Hebrew `he` |
| `hi-mr-ur` | Hindi `hi` (`hi-Deva`), Marathi `mr` (`mr-Deva`), Urdu `ur` |
| `hu-fi-et` | Hungarian `hu`, Finnish `fi`, Estonian `et` |
| `id-ms` | Indonesian `id`, Malay `ms` |
| `ja` | Japanese: `ja`, in Hiragana `ja-Hira`, in Katakana `ja-Kana` |
| `ka-hy` | Georgian `ka`, Armenian `hy` |
| `kk-ky` | Kazakh `kk`, Kyrgyz `ky` |
| `ko` | Korean `ko` |
| `ku` | Kurdish: Kurmanji `ku-Kurmanji`, Sorani `ku-Sorani` |
| `lt-lv` | Lithuanian `lt`, Latvian `lv` |
| `mn` | Mongolian `mn` |
| `my` | Burmese `my` |
| `nl-sv-no-da-is-af` | Dutch `nl`, Swedish `sv`, Norwegian `no-Bokmål`, `no-Nynorsk`, Danish `da`, Icelandic `is`, Afrikaans `af` |
| `pl-cs-sk` | Polish `pl`, Czech `cs`, Slovak `sk` |
| `ro-sq` | Romanian `ro`, Albanian `sq` |
| `ta-te-kn-ml` | Tamil `ta`, Telugu `te`, Kannada `kn`, Malayalam `ml` |
| `tg` | Tajik `tg` |
| `th-lo` | Thai `th`, Lao `lo` |
| `tk` | Turkmen `tk` |
| `tr-az` | Turkish `tr`, Azerbaijani `az` |
| `tt-ba` | Tatar `tt`, Bashkir `ba` |
| `uz` | English `en`, Uzbek: `uz-Latn`, `uz-Latin-Russian`, `uz-Cyrl` |
| `vi` | Vietnamese `vi` |
| `yue` | Cantonese `yue` |
| `zh` | Chinese: Simplified `zh-Hans`, Traditional `zh-Hant` |

The Language option also has short names: `no` is `no-Bokmål`, `nn` is `no-Nynorsk`, `zh` is `zh-Hans`, `uz` is `uz-Latn`
and `ku` is `ku-Kurmanji`. The list shows the languages of all models; the app stops if the chosen one is not in the
model.

One app runs one model. This project is tested mainly in Polish.

## Hardware

Made for 64-bit Intel and AMD machines. 64-bit ARM (`aarch64`, such as Raspberry Pi 4 and 5) is experimental: nobody has
confirmed yet that it works there. Reports are welcome.

## Network

Home Assistant reaches the app without an open port. Open port 10300 only for other Wyoming clients, and only inside
your network: the protocol has no password or encryption.
