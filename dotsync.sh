#!/usr/bin/env bash
# Guarda y sube los cambios del repo a GitHub.
# Uso: ./dotsync.sh ["mensaje opcional"]
# Alias sugerido (en ~/.zshrc o ~/.bashrc):
#   alias syncbackup='~/Informatica/dotfiles-hyperland/dotsync.sh'
set -euo pipefail
cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

git add -A
if git diff --cached --quiet; then
    echo "Nada que guardar."
    exit 0
fi
git commit -m "${1:-Backup $(date '+%Y-%m-%d %H:%M')}"
git push
