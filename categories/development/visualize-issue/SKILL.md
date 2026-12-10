---
name: visualize-issue
description: Review a GitHub or GitLab issue and its comments, then render the idea and its clarifications as one graphical HTML page that can be understood at a glance. Use when the user says "visualize issue" or wants an issue, its decisions or open points shown visually.
---

# Visualize Issue

Turns an issue thread into a one-page visual brief: what is asked, why, the decision rules, the answers given, and what is still open with a recommendation for each.

## Input

- Issue number or URL (required), e.g. `212`.
- Optional focus person, e.g. "the comments from Maya". Match them to a username in the thread. Their comments are the clarifications; everything else is context.

## Workflow

1. **Fetch.** Read the issue with its comments through the tracker's CLI: `gh issue view <N> --comments` on GitHub, `glab issue view <N> --comments` on GitLab (the repo's `git remote` tells which). Read linked issues the thread leans on (e.g. "see #187"); the "why" usually lives there.
2. **Review.** In the chat reply, summarise the ask, map each clarification to the question it answers, and list contradictions or gaps (conflicts with other issues, cases nobody answered). The focus person's answers are decisions; leave "needs sign-off from X" out of the open points.
3. **Design the page.** Three numbered, colour-coded bands, each with a big header (number, kicker, title, one-line subtitle), and a 3-tile nav at the top linking to `#problem`, `#solution`, `#questions`:
   1. **Problem** (red): the why.
   2. **Solution** (green): rules, cases, affected users, scope.
   3. **Questions & messages** (blue): the focus person's answers, then open points with recommendations.

   Inside the bands, pick visuals that fit the content rather than a fixed template:
   - why / problem today → explain the mechanism step by step (the rule that bites, then A → B → broken outcome, then its cost), more than one strip;
   - rules with cases → a decision flow with one coloured card per branch;
   - counts or splits → horizontal bars with a legend;
   - Q&A → one card per answer: the original question, short verdict, the person's words quoted, one-line implication;
   - in/out of scope → two side-by-side cards; mark the unchanged path grey/dashed;
   - UI behaviour or a screen term (dropdown, dialog, a field's value) → a real screenshot (step 4), else a small HTML mock.

   End with **open points and recommendations as paired rows** (number · open point · recommendation), most important first, one row per open point.
4. **Screenshots.** When a term or rule only makes sense on a screen (a field, a dropdown, a status), take real screenshots of the app and put each in the band it explains:
   - Run the app's dev server, or reuse one the user already runs. Log in, navigate to the screen, and screenshot it with headless Chrome or Playwright. With no usable login or data, ask the user for a test login.
   - Crop to the part that matters, mark it with a CSS outline/arrow overlay, and caption it in one line.
   - Embed each image as a `data:image/png;base64,…` URI, cropped to ≤1200 px wide, so the page stays one self-contained file.
   - Images already on the issue count too: download them through the tracker's CLI and embed them the same way.
   - No screenshot possible → a small HTML mock of the screen, labelled as a sketch.

   Screenshots live only in the page; they go to the issue only when the user asks.
5. **Write.** Start from [example.html](example.html), a finished page for a fictional issue in the approved look. Reuse its `<style>`, icon sprite, nav, band, step, case, answer-card and paired-row markup as they are, and replace only the content. Leave out components the issue has no content for; add icons to the sprite when needed. Output one self-contained file `issue-<N>.html`:
   - start with `<title>` (a 2–4 word name) and `<meta name="claude:viewport-fit-sides" content="cover">`, then `<style>`, as the example does;
   - colour tokens on `:root`, dark values (with `color-scheme:dark`) under `@media (prefers-color-scheme: dark){:root:not([data-theme="light"])}` and again under `:root[data-theme="dark"]`; `body` gets a token background;
   - inline CSS, no scripts; fonts only from Google Fonts;
   - icons: an inline SVG `<symbol>` sprite (Lucide-style line icons, `stroke="currentColor"`) used via `<use href>`, on section headings, a large one per step in the "why" strip, on case cards, answer verdicts and "Recommendation" tags; tint by meaning (red broken, green/blue cases, grey unchanged);
   - animate only the key spots with CSS: a red pulse on broken steps and the top-risk row, a blinking dot on their labels, gently moving arrows in the flow; slow (≥1 s cycles, no hard flashing) and off under `prefers-reduced-motion`;
   - laptop-first: wide container (`max-width:1440px`), side padding `max(clamp(16px,3vw,40px), env(safe-area-inset-left/right,0px))`, still readable at phone width.
6. **Publish.** With a claude.ai Artifact tool available, publish the file as an Artifact (`icon:"ticket"`, a one-sentence `description`); republish the same file path for later changes, which keeps the URL. Without one, wrap the file in a `<!doctype html><html><head><meta charset="utf-8">…</head><body>…</body></html>` skeleton and open it in the browser.
7. **Report.** Give the link or file path. An Artifact is private until shared from the page's Share menu.

## Writing rules

- Short labels over sentences; each card says one thing.
- Quote the focus person verbatim, at the strength they said it.
- Keep domain terms as written in the issue (e.g. field names in another language), with the API name in `code` when known.
- Translations are separate files; RTL pages use `dir="rtl"`, logical properties (`padding-inline-start`, `border-inline-start`), ← arrows, and keep code, IDs and foreign terms LTR. Translate quotes and show the original beneath.
- Post to the tracker only when the user asks; then reply inside the focus person's thread and keep it to a few lines.
