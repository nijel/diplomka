# Diploma thesis Make file

LATEX=cslatex
PDFLATEX=pdfcslatex
BIBTEX=bibtex
MAKEINDEX=makeindex
DVIPS=dvips
EPSPDF=epstopdf
SHELL=sh

TEXFILES    = $(shell find . -name \*.tex | grep -v '^\./tmp')
EPSFILES    = images/cvut.eps images/gammu-struktura.eps
PNGFILES    = images/kalcatel.png images/wammu.png images/wammu-edit.png images/wammu-sms.png images/wammu-search.png images/wammu-import.png
PNGEPSFILES = $(subst .png,.eps,$(PNGFILES))
EPSPDFFILES = $(subst .eps,.pdf,$(EPSFILES))


all: ps ps2 pdf changelog/changelog.ps

changelog/changelog.ps: changelog/changelog
	@echo 'Generating changelog.ps...'
	@a2ps -M A4 --right-footer='%s.' --left-footer --header="Pøíloha k diplomové práci - ChangeLog projektu Gammu" \
	--margin=30 \
	--left-title --center-title --right-title  -R -l 80 \
	-o changelog/changelog.ps changelog/changelog

ps: diplomka.ps

ps2: diplomka2.ps

dvi: diplomka.dvi

pdf: diplomka.pdf

dist: out-dist src-dist 

src-dist:
	@echo "Compress (sources)"
	@tar cjf ../diplomka--`tla logs | tail -n 1`--src.tar.bz2 $(shell tla inventory -s)

out-dist: diplomka.ps diplomka2.ps diplomka.dvi diplomka.pdf
	@echo "Compress (out)"
	@tar cjf ../diplomka--`tla logs | tail -n 1`--out.tar.bz2 diplomka.ps diplomka2.ps diplomka.dvi diplomka.pdf

arch-dist: clean
	@echo "Compress (arch)"
	@tar cjf ../diplomka--`tla logs | tail -n 1`--arch.tar.bz2 *

tmp/diplomka.dvi.aux tmp/diplomka.dvi.idx: $(TEXFILES)
	@test -f tmp/index.dvi.tex || touch tmp/index.dvi.tex
	@echo "Running LaTeX, init pass"
	@$(LATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 1)
	@mv -f tmp/diplomka.aux tmp/diplomka.dvi.aux
	@mv -f tmp/diplomka.idx tmp/diplomka.dvi.idx

tmp/diplomka.pdf.aux tmp/diplomka.pdf.idx: $(TEXFILES) $(EPSPDFFILES)
	@test -f tmp/index.pdf.tex || touch tmp/index.pdf.tex
	@echo "Running pdfLaTeX, init pass"
	@$(PDFLATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || $(PDFLATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 1)
	@mv -f tmp/diplomka.aux tmp/diplomka.pdf.aux
	@mv -f tmp/diplomka.idx tmp/diplomka.pdf.idx

tmp/diplomka.pdf.bbl: tmp/diplomka.pdf.aux literatura.bib literatura.bst
	@echo "Running bibtex (pdf)"
	@$(BIBTEX) tmp/diplomka.pdf.aux > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.pdf.blg; exit 2)

tmp/diplomka.dvi.bbl: tmp/diplomka.dvi.aux literatura.bib literatura.bst
	@echo "Running bibtex (dvi)"
	@$(BIBTEX) tmp/diplomka.dvi.aux > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.dvi.blg; exit 2)

tmp/index.pdf.tex: tmp/diplomka.pdf.idx misc/index.sty
	@echo "Running makeindex (pdf)"
	@$(MAKEINDEX) -s misc/index.sty tmp/diplomka.pdf.idx -o tmp/index.pdf.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.pdf.ilg; exit 3)

tmp/index.dvi.tex: tmp/diplomka.dvi.idx misc/index.sty
	@echo "Running makeindex (dvi)"
	@$(MAKEINDEX) -s misc/index.sty tmp/diplomka.dvi.idx -o tmp/index.dvi.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.dvi.ilg; exit 3)

diplomka.dvi: tmp/diplomka.dvi
	@cp tmp/diplomka.dvi diplomka.dvi

tmp/diplomka.dvi: $(TEXFILES) $(EPSFILES) $(PNGEPSFILES) tmp/index.dvi.tex tmp/diplomka.dvi.bbl
	@cp -f tmp/diplomka.dvi.bbl tmp/diplomka.bbl
	@echo "Running LaTeX step 1"
	@$(LATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 10)
	@echo "Running LaTeX step 2"
	@$(LATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 11)

diplomka.pdf: tmp/diplomka.pdf
	@cp tmp/diplomka.pdf diplomka.pdf

tmp/diplomka.pdf: $(TEXFILES) $(EPSPDFFILES) $(PNGFILES) tmp/index.pdf.tex tmp/diplomka.pdf.bbl
	@cp -f tmp/diplomka.pdf.bbl tmp/diplomka.bbl
	@echo "Running pdfLaTeX step 1"
	@$(PDFLATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 20)
	@echo "Running pdfLaTeX step 2"
	@$(PDFLATEX) --jobname=tmp/diplomka diplomka.tex > /dev/null 2>&1 < /dev/null || ( cat tmp/diplomka.log; exit 21)

diplomka.ps: diplomka.dvi
	@echo "Running dvips"
	@dvips diplomka.dvi -o diplomka.ps > tmp/diplomka.dvips 2>&1 || ( cat tmp/diplomka.dvips; exit 30)	

diplomka2.ps: diplomka.ps
	@echo "Running pstops"
	@pstops "2:0L@.7(19cm,0cm)+1L@.7(19cm,13cm)" -pa4 "diplomka.ps" "diplomka2.ps" > tmp/diplomka.pstops 2>&1 || ( cat tmp/diplomka.pstops; exit 40)

%.pdf: %.eps
	@echo "Running epdtopdf $<"
	@$(EPSPDF) $<

%.eps: %.png
	@echo "Converting to eps $<"
	@convert $< -colorspace GRAY $@

clean:
	@echo "Cleaning..."
	@rm -f tmp/*.* *.dvi *.pdf *.ps $(EPSPDFFILES)
