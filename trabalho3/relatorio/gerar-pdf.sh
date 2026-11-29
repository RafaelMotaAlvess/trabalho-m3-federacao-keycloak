#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
python3 - "$tmp" <<'PY'
from pathlib import Path
import re,sys
s=Path('relatorio/relatorio.md').read_text(encoding='utf-8').split('---',2)[2].lstrip()
def figure(m):
    title,path,width=m.groups()
    if not re.fullmatch(r'[A-Za-z0-9_./-]+',path):
        raise ValueError('Caminho de figura inesperado: '+path)
    safe=title.replace('&',r'\&').replace('%',r'\%').replace('_',r'\_')
    return ('\\begin{figure}[H]\n\\centering\n'
            +'\\caption{'+safe+'}\n'
            +'\\includegraphics[width='+str(int(width)/100)+r'\linewidth]{'+path+'}\n'
            +'\\par\\smallskip{\\small Fonte: Elaborado pelos próprios autores.\\par}\n'
            +'\\end{figure}')
s=re.sub(r'^!\[([^\]]+)\]\(([^)]+)\)\{\s*width=(\d+)%\s*\}\s*$',figure,s,flags=re.M)
Path(sys.argv[1]).write_text(s,encoding='utf-8')
PY
pandoc "$tmp" --from markdown --standalone --pdf-engine=xelatex \
 -V mainfont=Tinos -V fontsize=12pt -V papersize=a4 \
 -V geometry:top=3cm -V geometry:left=3cm -V geometry:right=2cm -V geometry:bottom=2cm \
 -V lang=pt-BR -V colorlinks=false -H relatorio/abnt-cabecalho.tex \
 -B relatorio/capa.tex --resource-path=. -o entrega/m3-relatorio.pdf
