.PHONY: render render-day2 preview render-local
render:
	quarto render index.qmd
	touch docs/.nojekyll
preview:
	quarto preview index.qmd
render-day2:
	quarto render day2.qmd
	touch docs/.nojekyll
# Day 1 with the lesson pages read from a local docs build (mkdocs build, served on
# 127.0.0.1:8765), to try the .docpage slides before the docs are published, and,
# if local/workshop.yml exists (gitignored), the workshop server and its pages.
render-local:
	quarto render index.qmd -M docs-base:http://127.0.0.1:8765/ $(if $(wildcard local/workshop.yml),--metadata-file local/workshop.yml)
	touch docs/.nojekyll
