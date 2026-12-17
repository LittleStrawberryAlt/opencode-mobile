# OpenCode Mobile: agent rules

iOS-only fork of [anomalyco/opencode-mobile](https://github.com/anomalyco/opencode-mobile) — the
app for iOS, the notification relay, and the packages they share — targeting iOS 18.0+. Read the
AGENTS.md of the folder you work in before changing it; each keeps its own rules, specs and
verification.

- iOS: [ios/AGENTS.md](ios/AGENTS.md) (the spec)
- Relay: [relay/README.md](relay/README.md)
- Packages: `packages/*`

- Default branch is `dev`. The app ships as an unsigned IPA built on every push to `dev`
  (`.github/workflows/ios-ipa.yml`); versioned releases are tagged `ios/v*`. The relay deploys from
  `dev` and `production`.
- Push notifications are native in OpenCode (`packages/core/src/push` in anomalyco/opencode). A
  change to the wire format touches that upstream repo and `relay` here.
