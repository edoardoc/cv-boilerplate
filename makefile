# Makefile

.DEFAULT_GOAL := output.pdf

TEX = pandoc
TEMPLATE = template.tex
INPUT = details.yml
CHECK_FILTER = check-rendered-sections.lua
src = $(TEMPLATE) $(INPUT) $(CHECK_FILTER)
FLAGS = --from=markdown --pdf-engine=xelatex
CHECK_FLAG = --lua-filter=$(CHECK_FILTER)

# Define the image name
IMAGE = cv-builder

# Where versioned release PDFs are written
OUT_DIR ?= $(HOME)/Desktop

# Files to watch for the entr command
WATCH_FILES = $(src) $(wildcard *.tex)

.PHONY: check clean docker docker-image versions watch-docker

versions: ## build edcv<X>.pdf and edcv<X>1.pdf into OUT_DIR (default ~/Desktop)
	OUT_DIR="$(OUT_DIR)" ./scripts/build-versions.sh

check: ## verify that every content section is rendered
	$(TEX) $(INPUT) --from=markdown --to=native --output=/dev/null $(CHECK_FLAG)

# build the output PDF directly on the host (if pandoc is installed)
output.pdf : $(src) | check
	$(TEX) $(INPUT) -o $@ --template=$(TEMPLATE) $(FLAGS)

clean : ## clean generated files
	rm -f output.pdf

docker-image: ## build the Docker image
	docker build -t $(IMAGE) .

docker: docker-image ## build output.pdf
	@echo "Running pandoc in Docker..."
	docker run --rm \
	-v "$(CURDIR):/data" -w /data $(IMAGE) \
	--template=/data/template.tex $(FLAGS) $(CHECK_FLAG) -o /data/output.pdf details.yml

watch: docker-image ## Continously build output.pdf
	@echo "Starting watch mode for files: $(WATCH_FILES)"
	@echo "Press Ctrl+C to stop watching."
	@ls $(WATCH_FILES) | entr -cs 'docker run --rm -v "$$(pwd):/data" -w /data $(IMAGE) --template=/data/template.tex $(FLAGS) $(CHECK_FLAG) -o /data/output.pdf details.yml && open output.pdf'

help: ## Help command
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
