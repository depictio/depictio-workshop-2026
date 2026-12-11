# Depictio hands-on workshop, Day 1

Slides for the online workshop of 15 December 2026, 10:00 to 12:00 CET. Quarto revealjs, built with the local `depictio-deck` extension: its stylesheet and icon set are those of the Depictio nf-core Summit 2026 deck, and its Lua filters turn the Markdown in `slides/` into that layout.

```bash
make render    # writes docs/day1.html (and the docs/index.html landing page)
make preview   # live preview
```

Slides are in `slides/`, one Markdown file per part (welcome, introduction, explore, design, load, wrap-up). The introduction has two Zoom polls, created in Zoom: the slides only show the questions. Speaker notes carry `[m:ss]` cues; per block they follow the time table (10:00–12:00: welcome 5, introduction 15, episodes 1–3 of 20 min with a 10-min hands-on each, break 10, showcases 10, wrap-up 5, questions 15). Slides cut from the main deck sit in the Backup section.

## Media

Screenshots and clips show the Depictio web interface. They were recorded without a terminal, at 1600x900.

| Files | Source | Depictio version |
|---|---|---|
| `assets/shots/app_*.jpg`, `assets/video/filter.mp4`, `groups.mp4`, `edit.mp4` | GitHub Codespace of the workshop, nf-core/ampliseq 2.18.0 AWS megatest | v1.20.1 |
| `assets/shots/hands_whatsnew.jpg` | Local `depictio local` server on pull request #1398 (What's new switched on), Palmer Penguins versioned demo with the 2009 season added | v1.21.0-b6 |
| `assets/shots/run_checks.jpg`, `hands_checks.jpg`, `assets/video/runfolder.mp4` | Local `depictio local` server on the main branch, same run with the demo metadata sheet; the home folder is shown as `~` and unrelated test projects are hidden from the list | v1.21.0-b6 |
| `assets/shots/hands_fromfile.jpg`, `assets/video/fromfile.mp4` | Local `depictio local` server on the main branch (a62e285f6), `assets/data/penguins.csv` uploaded as a new project, one cell edited | v1.21.0 |
| `assets/video/structure.mp4`, `genome.mp4` | Public server showcases.depictio.embl.org, nf-core/proteinfold and nf-core/chipseq dashboards | v1.20.5 |
| `assets/shots/v124/docbot.jpg` | Depictio docs built locally with DocBot switched on (`DEPICTIO_DOCS_DOCBOT=1`), lesson page 1 with the DocBot panel open, 26 Nov 2026 | docs, branch docs/workshop |
| `assets/shots/v124/showcases_thumbs.jpg` | Public server showcases.depictio.embl.org, Dashboards in Thumbnails view, anonymous, 26 Nov 2026 | v1.24.0 |
| `assets/shots/bioimage_mcmicro.jpg` | Earlier Depictio deck (nf-core/mcmicro dashboard) | earlier release |
| `assets/shots/toolstudio_ancombc.jpg` | Local Tool Studio dev server (branch `tool-studio/refonte`, c6613db7b, the version deployed in December), the `qiime2` ANCOM-BC catalog entry imported, step 3; captured at 1000x820, 2x | Tool Studio v0.2.0 |

The metadata columns `sampling_date`, longitude, latitude and `ctd_*` of the ampliseq demo were added for the demo and are not measurements.

## Credits

| Files | Origin and licence |
|---|---|
| `assets/icons/` | [Lucide](https://lucide.dev), ISC licence, see `assets/icons/LICENSE` |
| `assets/logos/dash.png`, `shiny.png`, `streamlit.png`, `gradio.png` | Project logos of Dash, Shiny, Streamlit and Gradio, copied from the SciLifeLab Data Centre webinar deck of 2 June 2026; used for identification only |
| `assets/logos/`, `assets/img/EMBL*`, `assets/funding/` | Logos of their respective owners, used for identification only |
| `assets/diagrams/cover.svg` | Drawn for this deck |
| `_extensions/depictio-deck/theme.scss`, `_icons.scss` | Depictio nf-core Summit 2026 deck; icons from Material Design Icons (Apache 2.0) and the sets named in `_icons.scss` |
| `assets/brand/`, `assets/js/rose.js` | Depictio logos and logo animation, from the same deck; nf-core, ampliseq and MultiQC logos belong to their owners, used for identification only |
| `assets/shots/hands_*.jpg`, `edit_layout.jpg` | Frames of the clips in `assets/video/`, except `hands_checks.jpg`, a screenshot of the same session as `runfolder.mp4` |
| `assets/logos/fw/` | Shiny, Streamlit, Plotly, Gradio, Jupyter, Python and RStudio logos, from the Depictio nf-core Summit 2026 deck; logos of their owners, used for identification only |
| `assets/logos/nfcore/` | nf-core pipeline logos, from each pipeline's repository (`docs/images/nf-core-<name>_logo_light.png`), trimmed; nf-core, used for identification only |
| `assets/shots/raredisease_parts.jpg` | Crop of the nf-core/raredisease template screenshot in the Depictio documentation (pipeline templates) |
| `assets/shots/ai_generate.png`, `app_campaign_map.jpg` | Depictio screenshots from the Depictio nf-core Summit 2026 deck (the AI assistant is PR #964, not released) |
| `assets/brand/serve_catalog.png` | Screenshot of the public SciLifeLab Serve app catalogue, June 2026, from the SciLifeLab Data Centre webinar of 2 June 2026 |
| `assets/serve_apps/` | Screenshots of public companion apps hosted on SciLifeLab Serve, from the Depictio nf-core Summit 2026 deck; each app belongs to the authors of the paper it ships with (cited on the slide) |
| `assets/shots/collab_*.jpg` | Screenshots from the Depictio documentation (comments and annotations guide, versioning guide; Palmer penguins example), resized or cropped |
| `assets/shots/hands_fromfile.jpg` | Screenshot of the same session as `assets/video/fromfile.mp4` |
| `assets/data/penguins.csv` | Palmer Penguins data (Horst, Hill and Gorman, `palmerpenguins` R package, CC0), as shipped with Depictio's penguins example; the two tables joined on `individual_id`, 342 penguins |
| `assets/fonts/` | Inter and JetBrains Mono, SIL Open Font License |
| `assets/flags/` | Flag drawings, public domain subject matter |
| `assets/people/` | Portraits of the speakers, reused from earlier decks; do not reuse elsewhere without asking them |
| `assets/img/qr-*.svg` | Generated QR codes |
