# OpenCode Mobile

The OpenCode app for iOS, the notification relay, and the packages they share.

| Folder | What | Stack |
| --- | --- | --- |
| [ios/](ios/) | OpenCode for iOS | SwiftUI, TCA, Tuist-style `Project.swift` |
| [relay/](relay/) | Notify relay: completion callbacks to APNs and FCM | Cloudflare Worker, Bun |
| [packages/voice-logs/](packages/voice-logs/) | Developer voice log sink | TypeScript, Worker |

## Branches and releases

Every change merges to `dev`. Each project ships on its own, from the workflows in
`.github/workflows`: the app releases from `dev` and is tagged `ios/v*`. The relay
deploys its dev stage from `dev`, and the live relay when `production` is fast-forwarded from `dev`.

## Fork notes

Private iOS-only fork of OpenCode Mobile, targeting iOS 18.0+ (upstream's minimum was iOS 26).
Android is removed, and Liquid Glass controls fall back to materials on iOS 18. The iOS IPA
workflow builds an unsigned IPA on every push to `dev` (or on demand): install it via AltStore or
Sideloadly, or sign the archive later.
