# all:
# 	latexmk -gg -bibtex-cond -pdf danctfceppg-modelo.tex
# clean:
# 	@rm -f *.out *.aux *.alg *.brf *.acr *.dvi *.gls *.log *.bbl *.blg *.ntn *.not *.lof *.lot *.toc *.loa *.lsg *.nlo *.nls *.ilg *.ind *.ist *.glg *.glo *.xdy *.acn *.idx *.loq *.synctex.gz *~
#

# Default project directories

AUX_DIR="./typeset/aux"
OUT_DIR="./typeset/output"
SVG_DIR="./typeset/svg-inkscape"
MD_DIR="./typeset/markdown"
IN_DIR="./typeset/"

STYLES_DIR="./typeset/pdfassets/styles"
STYLE="riceamasters"
# IN_DIR=markdown
IN_DIR=./

# Testing directories
TEST_OUT_DIR="./test/output"
TEST_AUX_DIR="./test/aux"

all: pdf

shclean:
	MODE="clean" . ./scripts/pdfbuilder.sh

# clean: $(OUT_DIR) $(AUX_DIR) $(SVG_DIR)
# 	rm -rf $(AUX_DIR)/*
# 	rm -rf $(OUT_DIR)/*
# 	rm -rf $(SVG_DIR)/*


$(OUT_DIR):
	@echo "|> Creating directory: $(OUT_DIR)"
	mkdir -p $@

$(AUX_DIR):
	@echo "|> Creating directory: $(AUX_DIR)"
	mkdir -p $@

$(SVG_DIR):
	@echo "|> Creating directory: $(SVG_DIR)"
	mkdir -p $@

pdf: init
	set -x
	#xelatex -no-pdf -interaction=nostopmode -file-line-error -shell-escape -recorder -output-directory="aux"  "./typeset/danctfceppg-modelo.tex"
	# xelatex -interaction=nostopmode -file-line-error -shell-escape -recorder -output-directory="$(AUX_DIR)"  "./typeset/danctfceppg-modelo.tex"
	MODE="xelatex-pdf" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"

slides: init
	MODE="slides-pdf" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"

MK_CONTEXT_PDF: init
	MODE="context-pdf" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"


trace_pdf: init
	set -x
	strace -f xelatex -no-pdf -interaction=nostopmode -file-line-error -shell-escape -recorder -output-directory="aux"  "./typeset/danctfceppg-modelo.tex"

#"main.tex"

# pdf: init
# 	set -x
# 	for f in $(IN_DIR)/*.md; do \
# 		FILE_NAME=`basename $$f | sed 's/.md//g'`; \
# 		echo $$FILE_NAME.pdf; \
# 		pandoc --standalone --template $(STYLES_DIR)/$(STYLE).tex \
# 			--from markdown --to context \
# 			--variable papersize=A4 \
# 			--output $(OUT_DIR)/$$FILE_NAME.tex $$f > /dev/null; \
# 		mtxrunjit --path=$(OUT_DIR) --script context $$FILE_NAME.tex > $(OUT_DIR)/context_$$FILE_NAME.log 2>&1; \
# 	done

html: init
	for f in $(IN_DIR)/*.md; do \
		FILE_NAME=`basename $$f | sed 's/.md//g'`; \
		echo $$FILE_NAME.html; \
		pandoc --standalone --include-in-header $(STYLES_DIR)/$(STYLE).css \
			--lua-filter=pdc-links-target-blank.lua \
			--from tex --to html \
			--output $(OUT_DIR)/$$FILE_NAME.html $$f \
			--metadata pagetitle=$$FILE_NAME;\
	done

init: dir MK_XELATEX_VERSION

# create ./output, ./aux, ./svg directories
dir:
	mkdir -p $(OUT_DIR)
	mkdir -p $(AUX_DIR)
	mkdir -p $(SVG_DIR)


MK_XELATEX_VERSION:
	MODE="xelatex-version" PDFBUILDER_VERBOSE="1" . "./scripts/pdfbuilder.sh"
	#xelatex -v

MK_PANDOC_VERSION:
	PANDOC_VERSION=`pandoc --version | head -1 | cut -d' ' -f2 | cut -d'.' -f1`; \
	if [ "$$PANDOC_VERSION" -eq "2" ]; then \
		SMART=-smart; \
	else \
		SMART=--smart; \
	fi \



