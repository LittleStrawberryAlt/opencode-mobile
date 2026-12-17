# OpenCode Mobile

The OpenCode app for iOS, the notification relay, and the packages they share.

| Folder | What | Stack |
| --- | --- | --- |
| [ios/](ios/) | OpenCode for iOS | SwiftUI, TCA, Tuist-style `Project.swift` |
| [relay/](relay/) | Notify relay: completion callbacks to APNs and FCM | Cloudflare Worker, Bun |
| [packages/voice-logs/](packages/voice-logs/) | Developer voice log sink | TypeScript, Worker |

## Branches and releases

Every change merges to `dev`. Versioned releases are cut from `dev` and tagged `ios/v*`. The relay
deploys its dev stage from `dev`, and the live relay when `production` is fast-forwarded from `dev`.

## Installing the IPA

The [iOS IPA workflow](.github/workflows/ios-ipa.yml) archives the app unsigned on every push to
`dev` (or on demand) and uploads `OpenCode-unsigned.ipa` as the `OpenCode-unsigned-ipa` artifact.

1. Open the repo's **Actions** tab, pick an **iOS IPA** run on `dev`, and download the
   `OpenCode-unsigned-ipa` artifact (kept for 14 days).
2. Sideload it with [AltStore](https://altstore.io), [Sideloadly](https://sideloadly.io), or
   [TrollStore](https://github.com/opa334/TrollStore), or sign it with your own Apple identity via
   `codesign` first.
3. iOS 18.0+ is required. Push notifications, voice calls, and the other system integrations work
   as upstream.

## Fork notes

Public iOS-only fork of [anomalyco/opencode-mobile](https://github.com/anomalyco/opencode-mobile),
targeting iOS 18.0+ (upstream's minimum was iOS 26). Android is removed, and Liquid Glass controls
fall back to materials on iOS 18.
