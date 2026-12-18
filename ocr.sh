#!/bin/bash
# OCR skanów PDF z zachowaniem numerów stron: wynik: sources/ocr/<nazwa>.pdf.txt (strony rozdzielone \f)
cd ~/zazamo/sources
for n in "$@"; do
  d=$(mktemp -d); pdftoppm -r 200 -gray raw/$n.pdf $d/p
  : > ocr/$n.pdf.txt
  for img in $(ls $d/p-*.pgm | sort -V); do tesseract $img - -l pol 2>/dev/null >> ocr/$n.pdf.txt; printf '\f' >> ocr/$n.pdf.txt; done
  rm -rf $d; echo "done $n"
done
