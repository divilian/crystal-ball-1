.DEFAULT_GOAL := all

BOOK_INPUTS := $(wildcard *.tex) \
	$(filter-out cover.pdf front_cover.pdf blank.pdf crystal1.pdf crystal1_wcover.pdf,$(wildcard *.pdf)) \
	$(wildcard *.png *.jpg *.jpeg *.eps)
COVER_FILES := front_cover.pdf blank.pdf

.PHONY: all
all: crystal1.pdf crystal1_wcover.pdf cover.pdf

crystal1.pdf: Makefile $(BOOK_INPUTS)
	@set -eu; \
	build_dir=$$(mktemp -d ./.crystal1-build.XXXXXX); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	ln -s -- $(addprefix ../,$(BOOK_INPUTS)) "$$build_dir/"; \
	( cd "$$build_dir"; \
	  pdflatex -halt-on-error -interaction=nonstopmode crystal1.tex && \
	  makeindex crystal1.idx && \
	  pdflatex -halt-on-error -interaction=nonstopmode crystal1.tex ); \
	mv -- "$$build_dir/$@" "$@"

# Export the layered artwork with GIMP 2.10's Script-Fu PDF exporter.
front_cover.pdf cover.pdf: %.pdf: %.xcf Makefile
	@set -eu; \
	build_dir=$$(mktemp -d "$$PWD/.cover-build.XXXXXX"); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	GIMP2_DIRECTORY="$$build_dir/gimp" COVER_XCF="$$PWD/$<" COVER_PDF="$$build_dir/$@" \
	  gimp-console --new-instance --no-interface --console-messages \
	  --batch-interpreter=plug-in-script-fu-eval \
	  --batch "$$(printf '%s\n' \
	    '(let* ((source (getenv "COVER_XCF"))' \
	    '       (output (getenv "COVER_PDF"))' \
	    '       (image (car (gimp-file-load RUN-NONINTERACTIVE source source)))' \
	    '       (layer (vector-ref (cadr (gimp-image-get-layers image)) 0)))' \
	    '  (file-pdf-save RUN-NONINTERACTIVE image layer output output TRUE TRUE FALSE)' \
	    '  (gimp-image-delete image))')" \
	  --batch '(gimp-quit FALSE)'; \
	test -s "$$build_dir/$@"; \
	mv -- "$$build_dir/$@" "$@"

crystal1_wcover.pdf: Makefile $(COVER_FILES) crystal1.pdf
	@set -eu; \
	build_dir=$$(mktemp -d ./.crystal1-build.XXXXXX); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	pdftk $(COVER_FILES) crystal1.pdf cat output "$$build_dir/$@"; \
	mv -- "$$build_dir/$@" "$@"
