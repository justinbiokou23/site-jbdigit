#!/bin/sh
# Copie du site sur GitHub Pages (https://justinbiokou23.github.io/site-jbdigit/)
# Le site principal est sur Cloudflare Pages (dossier dist/, liens à la racine) ; GitHub Pages
# sert le même site dans le sous-dossier /site-jbdigit, d'où une construction à part.
# Usage :  sh tools/publier-github-pages.sh
set -e
cd "$(dirname "$0")/.."
OUT="$(mktemp -d)/site"
JBDIGIT_DIST="$OUT" JBDIGIT_BASE_PATH=/site-jbdigit perl build.pl >/dev/null
cd "$OUT"
git init -q -b gh-pages
git add -A
git -c user.name=JBDigit -c user.email=jbdigit7@gmail.com commit -q -m "Copie GitHub Pages du site JBDigit"
git push -q -f git@github.com:justinbiokou23/site-jbdigit.git gh-pages
echo "GitHub Pages mis à jour : https://justinbiokou23.github.io/site-jbdigit/"
rm -rf "$(dirname "$OUT")"
