---
name: to-jpeg
description: Design a static image (cover photo, banner, job-ad header, social post or event visual) in a brand's own colours, fonts and logo, and render it to a sharp JPEG, with variants to choose from. Use when the user wants a cover, banner, header or post image, or a JPEG/PNG designed from a photo or a website.
---

# To JPEG

One designed image, written as a fixed-size HTML page and rendered with headless Chrome at 2× to a sharp JPEG. Every edit changes the page and renders again. Paths below that start with `scripts/` or `TECHNIQUES.md` are inside this skill's folder.

## Input

- **What it's for**: a job ad, an event, a launch, a profile cover.
- **Brand**: usually a website URL. Its colours, fonts, logo and wording are the material.
- **Photos**: optional, the user's own.
- **Size**: the platform's, when named. Otherwise 1920×1080; say so in the report.

| Use | Size |
| --- | --- |
| Website or job-board header, video thumbnail | 1920×1080 |
| LinkedIn or Facebook link image | 1200×627 |
| LinkedIn feed post, portrait | 1080×1350 |
| Instagram square | 1080×1080 |
| LinkedIn profile or page cover | 1584×396 |

## Steps

1. **Read the brand.** Run `scripts/brand.sh <url> <dir>/brand`. It saves the page, a screenshot, the most frequent hex colours, the font families and the logo candidates, and downloads the logo. Look at the screenshot and the logo, then settle the brand as 2–3 hex colours, a font (the nearest one installed when the brand's is a web-only kit, e.g. Futura for Futura PT), and the logo file. Take 3+ lines of copy from the site, in the site's language: its tagline, a call to action, real benefits or facts. Done when every colour, font and line on the image traces back to the site or to the user.
2. **Prepare the photos** in `<dir>`: scale each to at most 2000 px with `sips -Z 2000` (or ffmpeg), keeping the original. A cut-out of the subject comes from `scripts/cutout.swift` (macOS 14+). Check the cut-out on a solid colour and clean any leftovers, as described in [TECHNIQUES.md](TECHNIQUES.md#cut-out).
3. **Write the page** at `~/covers/<slug>/<slug>.html`, outside any repo. Pick the techniques from [TECHNIQUES.md](TECHNIQUES.md) that fit the brief. The page's contract:
   - `<meta name="jpeg-size" content="1920x1080">` in the head, and `html,body` at exactly that size with `overflow:hidden`;
   - photos and logo as relative paths beside the page; fonts installed on the machine; no network loads;
   - a type scale that reads at thumbnail size: headline 100 px or more on 1920 wide, nothing under 17 px;
   - the logo on a surface where every letter keeps its own colour and stays whole.
4. **Render and look.** Run `scripts/render.sh <page>`, which writes `<page>.jpg` beside it, then view the JPEG. Fix overflow, clipped letters, text colliding with other elements, low contrast over photos and empty bands, in one pass. Done when every element sits wholly inside its box and every line of text reads.
5. **Variants.** When the user asks for options, each one is a new page beside the others, `<slug>-v2-<look>.html` (e.g. `-v2-dark`, `-v3-red`), each different in layout or theme, not only in colour. A "second version of vN" is a new file `<slug>-vNb-<look>.html`. Earlier pages and JPEGs stay untouched. Show the set side by side with `scripts/compare.sh <dir>`, which writes `<dir>/compare-all.png`.
6. **Report.** Give the JPEG path for each image (and the compare sheet), the size and why, which copy came from the site, and anything you chose that the user should confirm, such as a job title or a date. Open the result with `open`.

An edit request changes the page it names and renders it again under the same name. Every other file stays as it is.
