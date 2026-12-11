.PHONY: render render-day2 preview render-local render-day2-local
render:
	quarto render day1.qmd
	quarto render index.qmd
	touch docs/.nojekyll
preview:
	quarto preview day1.qmd
render-day2:
	quarto render day2.qmd
	touch docs/.nojekyll
# The local renders go to local/deck/ (gitignored), so they never overwrite the public docs/.
# Day 1 with the lesson pages read from a local docs build (mkdocs build, served on
# 127.0.0.1:8765), to try the .docpage slides before the docs are published, and,
# if local/workshop.yml exists (gitignored), the workshop server and its pages.
render-local:
	quarto render day1.qmd --output-dir local/deck -M docs-base:http://127.0.0.1:8765/ $(if $(wildcard local/workshop.yml),--metadata-file local/workshop.yml)
# Day 2 with the same local-only extras: lesson pages from the local docs build (8765) and
# the workshop server in the side-by-side slides (local/workshop.yml, gitignored). Run
# `make render-day2` again before publishing: docs/day2.html is tracked.
render-day2-local:
	quarto render day2.qmd --output-dir local/deck -M docs-base:http://127.0.0.1:8765/ $(if $(wildcard local/workshop.yml),--metadata-file local/workshop.yml)
