#!/usr/bin/env bash
# Fills the blanks in every page, once, before you publish.
# Usage:
#   ./fill-in.sh "Gutta Pte. Ltd." "support@example.com" "Singapore" "17 December 2026"
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo 'Usage: ./fill-in.sh "Company legal name" "support email" "Country" "Effective date"' >&2
  exit 1
fi

COMPANY=$1 EMAIL=$2 COUNTRY=$3 DATE=$4

cd "$(dirname "$0")"
python3 - "$COMPANY" "$EMAIL" "$COUNTRY" "$DATE" <<'EOF'
import sys, glob, html
company, email, country, date = (html.escape(v) for v in sys.argv[1:5])
for path in glob.glob("*.html"):
    text = open(path, encoding="utf-8").read()
    text = (text.replace("{{COMPANY}}", company)
                .replace("{{EMAIL}}", email)
                .replace("{{COUNTRY}}", country)
                .replace("{{DATE}}", date))
    open(path, "w", encoding="utf-8").write(text)
EOF

if grep -l "{{" ./*.html; then
  echo "Some blanks are still open in the files above." >&2
  exit 1
fi
echo "All pages filled in."
