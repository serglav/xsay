# macOS voice availability

## macOS 26.5.2 on Apple silicon

Use the system voice by omitting the profile. To compare alternatives, open [System Settings → Accessibility → Read & Speak → System voice](https://support.apple.com/guide/mac-help/mchlp2290/mac). Preview voices, download the ones you want, then check the installed names with `say -v '?'`. A project profile alone cannot install a voice.

### US English voices observed on the test Mac

| macOS command | Name in the local speech inventory | Result |
|---|---|---|
| `say` without a voice option | System selection | Distinct render from explicitly selecting Voice 1 |
| `say -v "Voice 1"` | Aaron | Rendered speech |
| `say -v "Voice 4"` | Nora | Rendered speech |

The local `NSSpeechSynthesizer` inventory mapped these numbered voices to Aaron and Nora. `AVSpeechSynthesisVoice` did not list them or resolve the tested identifiers. [Apple describes restrictions on Siri voices in AVSpeechSynthesizer](https://developer.apple.com/videos/play/wwdc2020/10022/). The command-line results apply to this installation. They do not demonstrate access to [Siri AI Expressive Voices](https://support.apple.com/en-euro/guide/mac-help/mchl31570551/27/mac/27).

### Timing check

Using `say -r 180 -o` and xsay’s normal volume and pitch controls, we rendered the same two sentences with three different breaks after the period. The variants used punctuation alone, one 100 ms silence instruction, or three instructions requesting 200, 100 and 200 ms. For each of Aaron and Nora, all three outputs had identical decoded audio. The system default and Zoe produced different audio for each variant. Token durations are requested values. Results can vary with the voice and OS.

## Earlier installation tests on macOS 15 (March 2026)

The following historical checks found no supported command-line installer for Enhanced and Premium voices.

### Methods tested

| Method | Can install? | Details |
|--------|:---:|---------|
| `say` CLI | No | Playback only, no install capability |
| `softwareupdate` CLI | No | Wrong subsystem — handles OS/app updates, not voices |
| `defaults write com.apple.speech.*` | No | No download trigger keys exist |
| `NSSpeechSynthesizer` API (deprecated) | No | Enumerate only, no download method |
| `AVSpeechSynthesizer` API (current) | No | `AVSpeechSynthesisVoice(identifier:)` returns nil for non-installed |
| MDM configuration profiles | No | No voice payload type exists in Apple MDM spec |
| `assetsd` / MobileAsset (private) | Controls it internally | No public interface |
| Homebrew / community tools | No | `mklement0/voices` manages existing, can't download |
| AppleScript UI automation | Fragile | Breaks every macOS version — not viable |

## Voice Fallback Behavior (tested interactively)

When `say -v "NonInstalledVoice" "text"` is called:

1. **No error** — EXIT 0, no stderr output
2. **No auto-install** — voice is NOT downloaded
3. **Gender-matched fallback** — female voices fall back to Samantha, male voices fall back to system default male
4. **All non-installed female voices sound identical** — confirmed with Noelle, Susan, Karen
5. **Clear quality gap** — installed Enhanced/Premium vs fallback compact is audibly distinguishable at 200 wpm

## Voice Storage Architecture

| Tier | Location | Size |
|------|----------|------|
| Compact (ships with OS) | `/System/Library/SpeechBase/Voices/*.SpeechVoice` | 376KB-8.5MB |
| Compact neural models | `/System/Library/AssetsV2/com_apple_MobileAsset_TTSAXResourceModelAssets/` | `.caf` files per voice |
| Enhanced (downloaded) | MobileAsset cache (managed by `assetsd`) | 71-931 MB |
| Premium (downloaded) | MobileAsset cache (managed by `assetsd`) | 350-850 MB |

### Asset manifests on disk

| Manifest | Contains |
|----------|---------|
| `com_apple_MobileAsset_VoiceServices_CombinedVocalizerVoices.xml` | 41 CombinedVocalizer voices (Allison, Ava, Tom, etc.) with CDN download URLs |
| `com_apple_MobileAsset_MacinTalkVoiceAssets.xml` | Alex (844 MB), Vicki, legacy effects voices |
| `com_apple_MobileAsset_TTSAXResourceModelAssets.xml` | Neural model assets for ALL voices (Enhanced/Premium) — but `_DownloadSize=0` and no URLs (resolved dynamically) |

### CDN base URL (from CombinedVocalizer manifest)

```
https://updates.cdn-apple.com/2021/mobileassets/071-26769/D6BADDC4-9AA3-4948-9523-06C8708DD17D/
```

Download URLs exist in the manifest but Enhanced voices (TTSAXResourceModel) have `_DownloadSize: 0` — actual URLs are resolved dynamically at download time by `assetsd`. Cannot be curled directly.

## AVSpeechSynthesizer vs NSSpeechSynthesizer vs `say`

| Feature | `say` CLI | NSSpeechSynthesizer | AVSpeechSynthesizer |
|---------|:---:|:---:|:---:|
| `[[...]]` commands | Yes | Yes | No |
| Phoneme mode | Yes | Yes | No |
| Tune mode | Yes | Yes | No |
| Quality tier info | No | No | Yes (.quality property) |
| Gender info | No | No | Yes (.gender property) |
| Pitch control (modern voices) | Yes (`[[pbas]]` works!) | Yes | Yes (.pitchMultiplier) |
| Write to audio buffer | `-o file` | startSpeaking(to: URL) | write(:toBufferCallback:) |
| IPA pronunciation | No | No | Yes (SSML) |
| Install voices | No | No | No |
| Personal Voice | No | No | Yes (macOS 14+, auth required) |
| Deprecated? | No (CLI) | Yes (macOS 14+) | No (current API) |
