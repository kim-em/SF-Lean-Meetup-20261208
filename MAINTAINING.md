# Maintaining the deck

- `Slides.lean`: all content, as Verso markup.
  - Slide states (`%%% state := "..." %%%`): `title` (the opening and closing slides), `dense` (smaller type for long lists), `references` (two columns of small numbered entries).
  - `:::footer` adds a source line at the bottom of a slide.
  - `{evidence "name" "url"}[text]` (`Evidence.lean`) links `text` to `url`, and in the HTML deck shows `static/images/evidence/name.png` on hover.
  - `{animation "file.html"}[description]` (`Animation.lean`) shows `static/file.html` in an iframe that restarts each time its slide is shown. The PDF prints one still from it (its `showStill()`), linked to the online deck. `Main.lean` must copy the file into `_slides/`.
  - The "How does Tau Ceti work?" slides repeat one diagram, wrapped in `:::class "flow-focus flow-focus-NAME"` to highlight one box (NAME is `roadmaps`, `rubrics`, `pr`, `review` or `queue`; see `tools/fig_tauceti_flow.py` and `static/deck.css`).
- `tools/figures.py` regenerates the SVGs in `static/images/` from `tools/fig_*.py`; CI checks they are up to date. `Main.lean` inlines each SVG into the HTML, matching its file name and alt text, which must agree with the `figures` list there.
- `static/custom.css` and `static/layout.css` are verbatim from Joachim Breitner's deck; additions go in `static/deck.css`.
- `node slides-pdf.mjs --watch` runs `tools/figures.py` and rebuilds the HTML and PDF on every change. It needs Chromium, `pdfinfo` and `pdfunite`; set `CHROMIUM` if Chromium is not on `PATH`. It does not reload its own code, so restart it after editing `slides-pdf.mjs`. To keep it running independently of any terminal:

  ```
  systemd-run --user --unit=sf-meetup-pdf-watch -p WorkingDirectory=$PWD -p Restart=on-failure \
    --setenv=CHROMIUM=/path/to/chromium --setenv=PATH="$PATH" "$(command -v node)" $PWD/slides-pdf.mjs --watch
  ```

  Logs: `journalctl --user -u sf-meetup-pdf-watch -f`. Use `systemctl --user restart sf-meetup-pdf-watch` rather than `stop`, which deletes the transient unit.
- Builds warn that `Main.lean` imports VersoSlides without the module system. That is expected: `Main` imports `Slides`, and VersoSlides advises against making slides a module for now.

## Refreshing the Tau Ceti growth chart

Open https://taucetiproject.org/growth.html#loc in Chromium and select Dark and All. In the DevTools console, set the chart's container to 520px:

```js
document.querySelector('#loc svg[aria-label="Lines of Lean by day"]').parentElement.style.width = '520px';
```

After it redraws, select that SVG in Elements and choose Capture node screenshot. Save it as `static/images/tauceti-growth.png`, and update the date, counts and alt text in `Slides.lean` from https://taucetiproject.org/data/library-loc.json.
