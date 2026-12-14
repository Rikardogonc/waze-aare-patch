# AARE Waze guidance patch

Hands the navigation voice of a **patched Waze** to **AARE**, which plays it on the car's
Android Auto *guidance* channel - the same channel stock Android Auto uses. No screen capture,
no audio capture, no root, no TTS: Waze's own recorded prompts and alerts are what the driver
hears, so music ducks instead of stopping and the voice keeps the original Waze sound.

This repository contains **only the patch** (hook code, injection script, documentation).
It does not contain Waze, its APK, or any code extracted from it: you apply it to the copy of
Waze you own, on your own phone.

## How it works

```
Waze audio pipeline (ExoPlayer TeeAudioProcessor)
        |  handleBuffer(ByteBuffer) + flush(rate, channels)
        v
NavigationPcmClient  (smali, com.waze.aare)
        |  Binder: START / FEED / PROMPT_DONE
        v
AARE  NavigationPcmService  (net.prototux.aare.audio)
        v
Android Auto guidance channel  (car speakers, music ducked)
```

- `com/waze/aare/NavigationPcmClient` binds to AARE's `NavigationPcmService` and forwards the
  PCM chunks Waze already produced.
- Three hooks are injected into Waze's smali (see [docs/hook-points.md](docs/hook-points.md)).
- AARE writes the PCM to the guidance channel and keeps the stream reusable between prompts.
- If AARE is not installed, the client queues a bounded amount and gives up quietly; Waze keeps
  working normally.

## Requirements

- The Waze APK you use, **Waze 5.27.0.1 or 5.28.0.0** (tested; the anchors are version specific, other
  versions may work but are untested).
- Your phone's Waze splits (`split_config.arm64_v8a`, `split_config.xhdpi`, `split_config.pt`, ...).
- JDK 8+ (tested with 21).
- Python 3.8+.
- [baksmali/smali 3.x](https://github.com/baksmali/smali) (`baksmali.jar`, `smali.jar`).
- Android build-tools (`zipalign`, `apksigner`), through `ANDROID_HOME`.
- A keystore of your own (`keytool -genkeypair ...`).
- AARE with the `NavigationPcmService` support (see the AARE repository).

## Apply the patch

```powershell
# 1. put the pieces you already have on your phone in a folder
#    base.apk, split_config.arm64_v8a.apk, split_config.xhdpi.apk, split_config.pt.apk ...

# 2. run the pipeline
.\scripts\apply-patch.ps1 `
    -BaseApk  C:\waze\base.apk `
    -Keystore C:\waze\my.keystore -KeyAlias waze `
    -KeystorePass wazepatch -KeyPass wazepatch `
    -Splits   C:\waze\split_config.arm64_v8a.apk,C:\waze\split_config.xhdpi.apk,C:\waze\split_config.pt.apk
```

The script extracts `classes5.dex`, disassembles it, adds the client, injects the hooks,
reassembles, repacks, aligns and signs everything with your key. Output goes to `out\`.

## Install

The signature changed, so uninstall Waze first (it also removes its data: back up what you
need). Then:

```powershell
adb install-multiple -r -g --no-incremental `
  "out\base-signed.apk" "out\split_config.arm64_v8a-signed.apk" `
  "out\split_config.xhdpi-signed.apk" "out\split_config.pt-signed.apk"
```

## AARE side

In AARE, the guidance source is `TtsGuidanceSource` with the PCM bridge enabled
(`Settings.guidanceFromWaze`, on by default when the patched Waze signature is detected).
The car must be set to use the guidance channel for the navigation voice; AARE's connection
log shows the advertised audio channels.

## Check it

```powershell
adb logcat -s AareWazePcm Aare:I
```

You should see `AARE guidance bridge connected` when Waze starts, then PCM going to AARE when a
prompt plays. If you see `PCM arrived before binder`, AARE was not running yet; start it and the
queued audio is sent.

## Troubleshooting

- **No `AareWazePcm` lines**: the patch did not take (check `inject.py` output and that you
  installed the signed APK).
- **`bindService returned false`**: AARE is not installed, or its service is not exported.
- **Crackling or wrong speed**: the sample rate/channels Waze reports are forwarded as-is; check
  the `configure` line in the log.
- **Waze updates**: a new Waze version moves the anchors; update `scripts/inject.py` for it.

## Legal

This is a personal-use modification of an app you own a license for. Waze is a trademark of
Google; this project is not affiliated with Google or Waze. Do not redistribute the patched APK.
See [NOTICE.md](NOTICE.md).
