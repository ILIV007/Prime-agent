---
name: to-gif
description: Turn a technical concept into an animated LinkedIn infographic (GIF + MP4 + post caption) that walks one real-world example row by row. Use when the user wants a LinkedIn GIF, animation or infographic explaining a pattern, algorithm, protocol or system.
---

# To GIF

One portrait infographic, 1080×1350 (LinkedIn's 4:5 feed size). Its rows build up one after another, each row the next state of **one real-world example**, until the full picture holds on screen. The approved look is [examples/circuit-breaker.html](examples/circuit-breaker.html): read it before writing a new page and reuse its CSS, layout and `render(t)` engine, replacing only the content. Paths below that start with `scripts/` or `examples/` are inside this skill's folder.

## Input

A concept (e.g. "circuit breaker", "rate limiting with token bucket", "consistent hashing"), optionally with context: a conversation, code, a doc. The post is public: keep it generic. Leave out any company, client, product, repo, tenant or person name from the context, and recast it in a neutral domain everyone knows (payments, orders, logins, a video service), unless the user names what to show.

## Steps

1. **Pick the example.** A concrete scenario with realistic names, times and numbers: `POST /charges` to a payment provider at 09:01:04, not "service A, step 2". Numbers come from the real defaults of a well-known implementation or from the given context; check them against its docs or source when you can reach them. Done when every number in the story can be traced to a real default or the context.
2. **Write the story as rows**, 5–8 of them, each a later state than the one above:
   - rows 1–2 the normal case, then the trouble building up, with a running metric where one exists (the 0 → 20 → 45 → 50 % bar);
   - one **climax** row where the mechanism fires (a badge like "BREAKER OPENS · 1 alert" and a red glow);
   - one or two rows after it, then the resolution, as a two-way split when the outcome branches.

   Then the framing around the rows:
   - title bar: the concept's name and a one-line "what happens when …";
   - a state strip under it that lights up the current state as rows arrive, with the 3–5 rules as chips;
   - a legend of the row symbols;
   - two cards at the bottom with the gotchas people get wrong.
3. **Write the page** in a new folder `~/linkedin-gifs/<slug>/<slug>.html`, outside any repo, starting from the example. Keep its contract:
   - fixed 1080×1350 body, `overflow:hidden`, no external resources (system font stack);
   - `window.render(t)` draws the exact frame at `t` seconds with no timers or CSS animations, so the same `t` always gives the same picture;
   - `window.END` is the total length, 20–30 s;
   - timing: a row slides in over 0.35 s, its new items pop in 0.09 s apart, it holds 1.5 s; the climax holds about 2.6 s; the last frame holds about 4.5 s;
   - type: 15 px minimum, row titles about 23 px, so it reads on a phone.
4. **Check the layout.** Run `scripts/build.sh <page> <dir> --at <climax-time>,END` and look at both stills in `<dir>/stills`. Fix overflow, clipping, empty bands and crowding in one pass. Done when nothing overflows its row and the final frame fills the canvas.
5. **Build.** Run `scripts/build.sh <page> ~/linkedin-gifs/<slug>`. It writes `<slug>.gif`, `<slug>.mp4` and `<slug>-final.png`. It needs `ffmpeg` and Chrome; it installs `playwright-core` into `scripts/` on first run. Aim for a GIF under 5 MB; above that, lower `max_colors` in `build.sh` or shorten `END`.
6. **Write the caption.** The section below shows the shape. Every number in it matches the GIF.
7. **Report.** Give the paths to the GIF, MP4 and HTML, and the caption ready to paste. Suggest posting the MP4, which LinkedIn plays more reliably than a GIF. Open the GIF with `open`.

## Caption

- **Hook**: a bold one-line question in the example's terms ("Your API calls a payment provider. The provider goes down. Now what?").
- **The pain** without the mechanism: 2–3 sentences.
- **A plain analogy** in one line (a fuse, a bouncer, a ticket queue).
- **One line per state or step**, each led by the emoji colour the GIF uses (🟢 🔴 🟡), with the real numbers.
- **"Three details that are easy to get wrong"**: 1️⃣ 2️⃣ 3️⃣, each tied to a row of the GIF.
- **The outcome** in one sentence, then a question to the reader.
- **5–6 hashtags.**

Plain sentences, no "not X, but Y" framing. About 200–250 words.
