# Diploma thesis Make file
# $Id $


LATEX=cslatex
PDFLATEX=pdfcslatex
BIBTEX=bibtex
MAKEINDEX=makeindex
DVIPS=dvips
EPSPDF=epstopdf
LPR=lp
SHELL=/bin/sh -x

MAINFILE    = main.tex
PSFILE      = $(subst .tex,.ps,$(MAINFILE))
DVIFILE     = $(subst .tex,.dvi,$(MAINFILE))
PDFFILE     = $(subst .tex,.pdf,$(MAINFILE))
TEXFILES    = $(shell find . -name \*.tex)
EPSFILE    = $(shell find . -name \*.eps)
EPSPDFFILE = $(subst .eps,.pdf,$(EPSFILE))


all: pstwocol pdf

pstwocol: $(PSFILE)

dvi: $(DVIFILE)

ps: *.tex $(PSFILE)

pdf: *.tex $(EPSPDFFILE) $(PDFFILE)

print: $(PSFILE)
	$(LPR) $(PSFILE)

%.dvi: %.tex
	@set -e; pass=2; echo "Running LaTeX $<"; \
	while [ `$(LATEX) $< </dev/null 2>&1 | \
		 grep -c '^\(LaTeX Warning: Label(s) may\|No file \|! Emergency stop\)'` -ge 1 ]; do \
		if [ $$pass -eq 2 ]; then \
		  echo "Running BibTeX $(?:.tex=)" ;\
		  $(BIBTEX) $(<:.tex=);\
		  echo "Running makeindex $(?:.tex=)" ;\
		  $(MAKEINDEX) -s misc/index.sty $(<:.tex=) -o index.tex;\
		fi; \
		if [ $$pass -gt 3 ]; then \
			echo "Seems, something is wrong. Try by hands." ; exit 1 ; \
		fi; \
		echo "Re-running LaTeX $<, $${pass}d pass"; pass=$$(($$pass + 1)); \
	done

$(PDFFILE): $(TEXFILES)
	@set -e; pass=2; echo "Running PDFLaTeX $<"; \
	while [ `$(PDFLATEX) $< </dev/null 2>&1 | \
		 grep -c '^\(LaTeX Warning: Label(s) may\|No file \|! Emergency stop\)'` -ge 1 ]; do \
		if [ $$pass -eq 2 ]; then \
		  echo "Running BibTeX $(?:.tex=)" ;\
		  $(BIBTEX) $(<:.tex=);\
		  echo "Running makeindex $(?:.tex=)" ;\
		  $(MAKEINDEX) -s misc/index.sty $(<:.tex=) -o index.tex;\
		fi; \
		if [ $$pass -gt 3 ]; then \
			echo "Seems, something is wrong. Try by hands." ; exit 1 ; \
		fi; \
		echo "Re-running PDFLaTeX $<, $${pass}d pass"; pass=$$(($$pass + 1)); \
	done

%.ps: %.dvi
	$(DVIPS) $< -o $@

%.pdf: %.eps
	$(EPSPDF) $<

publish: ps pdf
	cvs2cl *.tex
	scp main.ps main.pdf ChangeLog krala@isp1.viapraga.cz:/var/www/www.bobek.cz/skola/thesis/


clean:
	rm -f *~ *.bak *.aux *.bbl *.blg *.log *.toc *.lof *.lot *.idx $(PSFILE) $(DVIFILE) $(PDFFILE) $(EPSPDFFILE) index.tex *.out
