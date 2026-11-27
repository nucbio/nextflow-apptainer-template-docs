User documentation for [nextflow-apptainer-template](https://github.com/nucbio/nextflow-apptainer-template),
built with [Quarto](https://quarto.org).

The site is rendered locally into `docs/` and served by GitHub Pages from `main` / `docs`
(https://nucbio.github.io/nextflow-apptainer-template-docs/).

## Pages

| File | Content |
|------|---------|
| `index.qmd` | overview, quick start |
| `get-started.qmd` | requirements, download, first (test) run |
| `new-project.qmd` | turn the template into an analytical project / your own pipeline |
| `add-analytic.qmd` | add a module (step by step, with all variants) |
| `configuration.qmd` | `params.yml`, `run.sh`, results |
| `structure.qmd` | every folder and file of the template |
| `how-it-works.qmd` | the Nextflow part, the Apptainer part and how they work together |
| `container.qmd` | the Apptainer image: contents, build, adding software |
| `releases.qmd` | versions, `release.sh`, reproducing an old run |
| `architecture.qmd` | design decisions for reproducibility and scalability |

The template version shown in the footer is set in `_variables.yml`; keep it equal to
`manifest.version` in the template's `nextflow.config`.

Every page sets `engine: markdown` in its front matter: code examples containing
```` ```{r} ```` chunks are shown, never executed.

## Build

`build.sh` renders the site. Before rendering it copies `manifest.version` and the image
name from the template's `nextflow.config` (`$TEMPLATE_DIR`, default
`../nextflow-apptainer-template`) into `_variables.yml`, so the footer always shows the
current template version.

```bash
./build.sh                          # render all *.qmd -> docs/
./build.sh --preview                # live preview in the browser
./build.sh --publish -m "docs: ..." # render, commit, push (GitHub Pages serves docs/)
./build.sh --no-sync                # don't touch _variables.yml
TEMPLATE_DIR=/path/to/template ./build.sh
```

Requires Quarto (tested with 1.11.9). No R or Python is needed: every page uses
`engine: markdown`.
