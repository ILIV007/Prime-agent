# Reverse Engineering

*Understanding compiled and shipped artifacts — and hardening your own against it.*

Back to the [root README](../../README.md).

| Skill | What it does | Why it's here | Requires | Source |
|---|---|---|---|---|
| [blind-llm-agents](blind-llm-agents/) | Hardens release artifacts against AI reverse-engineering agents with decoys, analysis-budget exhaustion and dead ends, driven by the bla-agents CLI. | The defensive mirror of REA: REA takes artifacts apart; this protects your own releases from being taken apart. | bla-agents CLI | [qybaihe/bla](https://github.com/qybaihe/bla) @ eb44984 |
| [reverse-api-engineer](reverse-api-engineer/) | Reverse engineer a website's private HTTP API into a typed, runnable client: a browser performs the task while the rae CLI reads the site's real network traffic, then a model writes the client, with a capture-generate-verify loop. Use when a site has no public API, or the public one lacks what the browser can do. | The collection can scrape pages (Scrapling) and read docs, but nothing turns a site's private network traffic into a typed API client; this is that missing procedure, complementary to Scrapling rather than a duplicate. | reverse-api-engineer CLI (rae) | [kalil0321/reverse-api-engineer](https://github.com/kalil0321/reverse-api-engineer) @ 5868cae |
| [reverse-engineer-anything](reverse-engineer-anything/) | Reverse engineers binaries, Electron/JS apps, .NET, firmware, and browser targets with REA, backed by runtime evidence. | The owner's reverse-engineering workhorse: explains features, compares versions, and guides reconstructions from real artifacts. | REA toolchain (optional) | [morluto/rea](https://github.com/morluto/rea) @ d7df9df |
