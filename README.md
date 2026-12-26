# ChapterCityScanlators

Source manifest repository of declarative `schema_version: 1` YAML scanlator definitions for [Chapter City](https://github.com/ddervisis/ChapterCity).

## Usage in Chapter City

1. Open **Settings → Indexers** in Chapter City.
2. Paste this repository's raw `manifest.json` URL into **Source Manifest URL or Local Path**:
   ```text
   https://raw.githubusercontent.com/ddervisis/ChapterCityScanlators/main/manifest.json
   ```
3. Click **Save Changes** in the top toolbar.
4. Click **Choose Sources** to pick which scanlators you want synced (and optionally auto-enabled as Direct YAML indexers), then click **Save & Sync Selected**.

## Repository Layout

```text
.github/workflows/
  validate.yml            # CI check ensuring manifest.json matches sources/*.yaml
manifest.json             # SHA-256 verified index of all available sources consumed by Chapter City
scripts/
  build-manifest.sh       # Recomputes manifest.json & SHA-256 digests from sources/*.yaml
sources/                  # Declarative schema_version: 1 YAML scanlator definitions (<id>.yaml)
```

See `manifest.json` for the complete list of currently supported sources. Note that JS-heavy sources (such as `comix`) require a **Headless Browser URL** configured in **Settings → Indexers**.

## Adding or Updating a Source

1. Add or edit `sources/<id>.yaml` (the filename must match the top-level `id:` field, and file size must stay under 256 KiB).
2. Regenerate `manifest.json` so every SHA-256 digest matches the exact YAML file bytes:
   ```bash
   ./scripts/build-manifest.sh
   ```
3. Verify the definition using **Settings → Indexers → Test Scraper** in Chapter City.
