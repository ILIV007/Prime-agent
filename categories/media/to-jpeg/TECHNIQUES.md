# Techniques

Building blocks for a `to-jpeg` page. Each is a pattern to adapt, with the measure that keeps it from overdoing it. Brand colours below are placeholders (`--brand`, `--ink`).

## Background

**Mesh gradient.** Stack soft `radial-gradient`s over a base `linear-gradient`. Keep the text side near-neutral, and let the brand colour warm only the area behind the subject at low strength. A strong colour field behind a photo reads as too much.

```css
.mesh{position:absolute;inset:0;background:
  radial-gradient(900px 700px at 12% 18%,#fff,transparent 60%),
  radial-gradient(800px 800px at 78% 52%,rgb(from var(--brand) r g b / .16),rgb(from var(--brand) r g b / .06) 35%,transparent 65%),
  linear-gradient(115deg,#f6f4f2,#eee7e5)}
```

Dark theme: the same stack on near-black (`#0c0c0e`), with one brand glow at about `.3` behind the subject.

**Grain.** An SVG noise layer over everything makes flat gradients feel printed:

```html
<svg class="grain" width="100%" height="100%"><filter id="n"><feTurbulence type="fractalNoise" baseFrequency=".8" numOctaves="3"/><feColorMatrix values="0 0 0 0 .5  0 0 0 0 .5  0 0 0 0 .5  0 0 0 .3 0"/></filter><rect width="100%" height="100%" filter="url(#n)"/></svg>
```

`.grain{position:absolute;inset:0;opacity:.3;mix-blend-mode:multiply}` (`overlay` on dark).

**Concentric rings** behind a photo: `repeating-radial-gradient(circle at 80% 50%,transparent 0 43px,rgba(17,17,19,.13) 43px 45px)`. At under `.1` opacity and 1 px they vanish; keep them at about `.13` and 2 px.

**Brand panel with a rounded edge.** A solid brand block holding white text, its inner edge a half pill: `width:1300px;border-radius:0 999px 999px 0`.

## Photo frames

**Pill.** `border-radius:999px` on a tall box, the photo inside with `object-fit:cover` and an `object-position` that keeps the face in the upper third.

**Offset ring.** A thin brand line with a gap around the shape gives it a clean edge on a light background: `outline:3px solid var(--brand);outline-offset:14px` (Chrome draws the outline along the radius).

**Logo-echo rings.** When the logo holds a ring or dot, frame the photo the same way: brand ring (padding plus gradient background), white ring, photo. A dot in the logo's colours beside the frame repeats it.

**Black and white.** `filter:grayscale(1) contrast(1.08)` keeps a photo from fighting the brand colour. Darken the bottom (`linear-gradient(180deg,transparent 60%,rgba(0,0,0,.5))` as an `::after`) wherever a label sits on it.

## Cut-out

`swift scripts/cutout.swift photo.jpg cutout.png` uses Apple's Vision subject lift (macOS 14+) and keeps the full canvas, so the subject stays where it was in the photo.

Check it on a solid colour before using it:

```sh
ffmpeg -f lavfi -i color=c=0xE2001A:s=<W>x<H> -i cutout.png -filter_complex "[0][1]overlay" -frames:v 1 check.png
```

Background scraps the model kept (a pale patch behind the hair, a mirror) come off with a `geq` alpha rule limited to their rows, which clears bright, grey pixels there and leaves the hair:

```sh
ffmpeg -i cutout.png -vf "format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='if(lt(Y,640)*gt((r(X,Y)+g(X,Y)+b(X,Y))/3,130)*lt(abs(r(X,Y)-b(X,Y)),30),0,alpha(X,Y))'" cutout-clean.png
```

Look again and tighten the rows or add a box (`gt(X,..)*lt(X,..)`) until only the subject is left.

**Pop-out.** Put the cut-out over a brand-coloured pill that rises from the bottom of its tile, sized so the head clears the pill's top by about one head and the elbows pass its sides. The subject breaking the frame is what makes it read as a pop-out; when the subject covers the whole shape, shrink the subject or widen the pill.

## Type

- **Bold sans with a serif-italic accent**: the headline in the brand's sans, one word in an italic serif (Didot, Bodoni 72, Iowan Old Style) in the brand colour, e.g. "Dein Job mit *Zukunft*."
- **Spaced eyebrow** over the headline: 20–22 px, uppercase, `letter-spacing:.3em`, muted.
- **Outlined giant word** behind a subject: `color:transparent;-webkit-text-stroke:2px rgba(17,17,19,.15)`, at a size where it is still readable; a word half hidden behind the subject reads as a mistake.

## Elements

**Liquid glass label** over a photo or colour:

```css
.glass{border-radius:99px;padding:16px 30px;color:#fff;text-shadow:0 1px 8px rgba(0,0,0,.35);
  background:linear-gradient(135deg,rgba(255,255,255,.45),rgba(255,255,255,.14));
  border:1.5px solid rgba(255,255,255,.7);backdrop-filter:blur(18px) saturate(1.5);
  box-shadow:inset 0 1px 0 rgba(255,255,255,.9),0 18px 40px rgba(0,0,0,.28)}
```

White text on glass needs a dark area behind it; over a bright sky, darken the photo there or tint the glass dark.

**Rotating-text badge.** A circle with text on a path, its centre built from the logo's own mark. Overlapping two areas ties them together.

```html
<svg viewBox="0 0 240 240" width="230" height="230">
  <defs><path id="circ" d="M120,120 m-88,0 a88,88 0 1,1 176,0 a88,88 0 1,1 -176,0"/></defs>
  <circle cx="120" cy="120" r="118" fill="var(--ink)"/>
  <text font-weight="700" font-size="19" letter-spacing="5.2" fill="#fff"><textPath href="#circ">APPLY NOW • BRAND NAME • </textPath></text>
  <circle cx="120" cy="120" r="52" fill="var(--brand)"/>
</svg>
```

Tune `letter-spacing` until the text closes the circle with one separator gap.

**Bento grid.** Rounded tiles (`border-radius:40px`, 20 px gaps), each saying one thing. Three or four tiles carry a cover: headline and action, photo, benefits. More reads as busy.

**Chips.** Real benefits from the site as pills; frosted on light (`rgba(255,255,255,.55)` plus `backdrop-filter`), outlined on colour (`rgba(255,255,255,.14)` with a `.38` border).

## Logo

**On a dark or brand background**, recolour a black wordmark to white and keep its accent colour with one `feColorMatrix`. For black → white, white → white and a red accent `(R,G,B)` → itself, solve each output channel as `a·R + b·G + c·B + d` from those three points. For a red near `#E2001A`:

```html
<filter id="white" color-interpolation-filters="sRGB"><feColorMatrix values="-0.129 0.129 0 0 1  -1.129 1.129 0 0 1  -1.145 0 1.145 0 1  0 0 0 1 0"/></filter>
```

`.logo{filter:url(#white)}`. Check the accent still matches; a logo whose accent sits on the same colour as the background goes in a tag instead.

**In a tag**: a white pill behind the logo, its side padding at least half the tag's height (`padding:16px 44px` on an 80 px tag), so the rounded ends never cut the first or last letter.
