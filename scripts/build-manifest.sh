#!/usr/bin/env bash
set -euo pipefail

# Regenerates manifest.json from sources/*.yaml with deterministic ordering and SHA-256 digests.
# Zero external dependencies beyond bash, sha256sum (or shasum -a 256), and standard coreutils.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCES_DIR="$ROOT_DIR/sources"
OUT_FILE="$ROOT_DIR/manifest.json"

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

yaml_scalar() {
  local file="$1"
  local key="$2"
  awk -v k="$key" '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    $0 ~ "^" k ":[[:space:]]*" {
      sub("^" k ":[[:space:]]*", "", $0)
      sub(/[[:space:]]+#.*$/, "", $0)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", $0)
      if ((substr($0, 1, 1) == "\"" && substr($0, length($0), 1) == "\"") ||
          (substr($0, 1, 1) == "'"'"'" && substr($0, length($0), 1) == "'"'"'")) {
        $0 = substr($0, 2, length($0) - 2)
      }
      print $0
      exit
    }
  ' "$file"
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

shopt -s nullglob
mapfile -t files < <(printf '%s\n' "$SOURCES_DIR"/*.yaml "$SOURCES_DIR"/*.yml | LC_ALL=C sort)

if [[ ${#files[@]} -eq 0 ]]; then
  echo "error: no YAML definitions found in $SOURCES_DIR" >&2
  exit 1
fi

tmp_out="$(mktemp)"
trap 'rm -f "$tmp_out"' EXIT

{
  printf '{\n'
  printf '  "schema_version": 1,\n'
  printf '  "definitions": [\n'

  first=1
  for f in "${files[@]}"; do
    rel="sources/$(basename "$f")"
    id="$(yaml_scalar "$f" "id")"
    name="$(yaml_scalar "$f" "name")"
    base_url="$(yaml_scalar "$f" "base_url")"
    preset="$(yaml_scalar "$f" "preset")"
    language="$(yaml_scalar "$f" "language")"
    nsfw="$(yaml_scalar "$f" "nsfw")"
    version="$(yaml_scalar "$f" "version")"
    sha="$(hash_file "$f")"

    if [[ -z "$id" ]]; then
      echo "error: $rel is missing top-level 'id:'" >&2
      exit 1
    fi
    if [[ "$(basename "$f" .yaml)" != "$id" && "$(basename "$f" .yml)" != "$id" ]]; then
      echo "error: $rel filename must match id '$id'" >&2
      exit 1
    fi

    [[ -n "$name" ]] || name="$id"
    [[ -n "$language" ]] || language="en"
    [[ -n "$preset" ]] || preset="generic_html"
    [[ -n "$version" ]] || version="1.0.0"
    if [[ "$nsfw" == "true" ]]; then
      nsfw_json="true"
    else
      nsfw_json="false"
    fi

    if [[ $first -eq 0 ]]; then
      printf ',\n'
    fi
    first=0

    printf '    {\n'
    printf '      "id": "%s",\n' "$(json_escape "$id")"
    printf '      "name": "%s",\n' "$(json_escape "$name")"
    printf '      "version": "%s",\n' "$(json_escape "$version")"
    printf '      "language": "%s",\n' "$(json_escape "$language")"
    printf '      "nsfw": %s,\n' "$nsfw_json"
    printf '      "base_url": "%s",\n' "$(json_escape "$base_url")"
    printf '      "preset": "%s",\n' "$(json_escape "$preset")"
    printf '      "url": "%s",\n' "$(json_escape "$rel")"
    printf '      "sha256": "%s"\n' "$sha"
    printf '    }'
  done

  printf '\n  ]\n'
  printf '}\n'
} >"$tmp_out"

mv "$tmp_out" "$OUT_FILE"
chmod 0644 "$OUT_FILE"
echo "Wrote $OUT_FILE (${#files[@]} definitions)"
