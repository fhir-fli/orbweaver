#!/usr/bin/env bash
# Builds the topic playground (lib/main_playground.dart) as a Flutter web app
# and copies it, plus the JSON Schemas, into the documentation site:
#
#   fhir_fli_documentation/jaspr/web/orbweaver_demo/      the playground (iframe)
#   fhir_fli_documentation/jaspr/web/orbweaver/schema/    topic/book/formulary/index schemas
#
# The docs site serves jaspr/web/ statically, so the schemas land at the
# `$id` URLs written inside them. Commit and push the docs repo to deploy.
#
# Usage: tool/publish_playground.sh [path-to-fhir_fli_documentation]
set -euo pipefail
cd "$(dirname "$0")/.."

DOCS="${1:-../fhir_fli_documentation}"
BASE="/fhir_fli_documentation/orbweaver_demo/"
[ -d "$DOCS/jaspr/web" ] || { echo "no docs site at $DOCS" >&2; exit 1; }

# The WHO Pocket Book stays out of anything on the web: neither WHO licence
# (202610340, 202611859) covers web distribution, only the app stores. The
# playground's samples are all ProtocolBook, WVEMS and calculators, so drop
# the who_imci asset folders from the bundle for this build, then restore.
restore() { [ -f pubspec.yaml.bak ] && mv pubspec.yaml.bak pubspec.yaml; }
trap restore EXIT
cp pubspec.yaml pubspec.yaml.bak
grep -v 'assets/books/who_imci/' pubspec.yaml.bak > pubspec.yaml

rm -rf build/web
flutter build web -t lib/main_playground.dart --release --no-tree-shake-icons --base-href "$BASE"
sed -i 's#<title>[^<]*</title>#<title>Orbweaver Playground</title>#' build/web/index.html
sed -i 's#"name": *"[^"]*"#"name": "Orbweaver Playground"#; s#"short_name": *"[^"]*"#"short_name": "Orbweaver"#' build/web/manifest.json

rm -rf "$DOCS/jaspr/web/orbweaver_demo"
cp -r build/web "$DOCS/jaspr/web/orbweaver_demo"
if find "$DOCS/jaspr/web/orbweaver_demo" -path '*who_imci*' | grep -q .; then
  echo "WHO material found in the playground build; refusing" >&2
  rm -rf "$DOCS/jaspr/web/orbweaver_demo"
  exit 1
fi
mkdir -p "$DOCS/jaspr/web/orbweaver/schema"
cp schema/*.schema.json "$DOCS/jaspr/web/orbweaver/schema/"

echo "playground -> $DOCS/jaspr/web/orbweaver_demo ($(du -sh "$DOCS/jaspr/web/orbweaver_demo" | cut -f1))"
echo "schemas    -> $DOCS/jaspr/web/orbweaver/schema"
ls "$DOCS/jaspr/web/orbweaver/schema"
