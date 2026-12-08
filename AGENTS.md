# AGENTS.md

## What this repo is

Two CV layouts built with pandoc + XeLaTeX from YAML:

- `details.yml` + `template.tex` — the full CV (all experience, projects, education).
- `variants/one-page/` — a self-contained condensed layout (`details.yml`,
  `template.tex`, `assets/`), used for the one-page version.

The one-page variant is intentionally different, not a subset build: it has its own
wording, condensed roles, a different intro and skills list, and no projects section.
When a fact changes in the main `details.yml`, update
`variants/one-page/details.yml` by hand too (the dates and role names must match).

## Build

Full CV:

```sh
make                 # writes output.pdf
```

One-page CV:

```sh
cd variants/one-page
pandoc details.yml -o ../../output-one-page.pdf \
  --template=template.tex --from=markdown --pdf-engine=xelatex
```

Both at once, under versioned names, written to `~/Desktop`:

```sh
make versions                      # picks the next letter automatically
scripts/build-versions.sh          # same thing directly
scripts/build-versions.sh s        # force a letter
```

Set `OUT_DIR=/some/dir` (or `make versions OUT_DIR=...`) to write elsewhere.

## Release naming

Each update produces two files named after the same letter, in alphabetical order,
in `~/Desktop`:

- `edcv<X>.pdf` — full CV
- `edcv<X>1.pdf` — one-page CV

The letter moves forward each time (`edcvr.pdf`/`edcvr1.pdf` → `edcvs.pdf`/`edcvs1.pdf` → …).
`scripts/build-versions.sh` finds the highest existing letter by scanning the repo
root and the output directory, then uses the next one; pass the letter to override.
Do not reuse or skip letters.

This iteration produced `edcvs.pdf` and `edcvs1.pdf`.

## Notes

- Builds need pandoc and XeLaTeX. This machine's BasicTeX install needs
  `enumitem`, `titlesec` and `needspace` in the user tree
  (`tlmgr init-usertree && tlmgr --usermode install enumitem titlesec needspace`);
  the Docker image already includes them.
- `make check` verifies every list/map in `details.yml` is actually rendered by
  `template.tex`. It is also run by `scripts/build-versions.sh` for the full CV.
- Generated PDFs (`output.pdf`, `edcv*.pdf`) are not tracked; only sources are.
