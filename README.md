<h1 align="center">ChapterCityScanlators</h1>

<p align="center">
  Community-maintained declarative <code>schema_version: 1</code> YAML scanlator definitions and SHA-256 verified manifest for <a href="https://github.com/ddervisis/ChapterCity"><strong>Chapter City</strong></a>.
</p>

<p align="center">
  <a href="https://github.com/ddervisis/ChapterCityScanlators/actions/workflows/validate.yml"><img src="https://github.com/ddervisis/ChapterCityScanlators/actions/workflows/validate.yml/badge.svg?branch=main" alt="Validate Manifest"></a>
  <img src="https://img.shields.io/badge/Schema-v1-8fd0a8?labelColor=231e2d" alt="Schema v1">
  <a href="https://github.com/ddervisis/ChapterCity"><img src="https://img.shields.io/badge/For-Chapter%20City-b9b6fb?labelColor=231e2d" alt="For Chapter City"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/ddervisis/ChapterCityScanlators" alt="License: GPL-3.0"></a>
</p>

<p align="center">
  <a href="#-usage-in-chapter-city">Usage</a> ·
  <a href="#-repository-layout">Layout</a> ·
  <a href="#-adding-or-updating-a-source">Contributing</a>
</p>

---

## 🚀 Usage in Chapter City

1. Open **Settings → Indexers** in [Chapter City](https://github.com/ddervisis/ChapterCity).
2. Paste this repository's raw `manifest.json` URL into **Source Manifest URL or Local Path**:
   ```text
   https://raw.githubusercontent.com/ddervisis/ChapterCityScanlators/main/manifest.json
   ```
   *(Or point to a local mount such as `/scanlators/manifest.json` using the built-in File Browser.)*
3. Click **Save Changes** in the top toolbar.
4. Click **Choose Sources** to pick which scanlators to sync (and optionally auto-enable them as Direct YAML indexers), then click **Save & Sync Selected**.

> **Note:** Browse [`manifest.json`](manifest.json) for the current list of available definitions and presets. JS-heavy sources require a **Headless Browser URL** (e.g. `http://browser:9222` running `chromedp/headless-shell`), and Cloudflare-protected sources work best with a **FlareSolverr URL** configured in **Settings → Indexers**.

## 🗂️ Repository Layout

```text
.github/workflows/
  validate.yml            # CI check ensuring manifest.json matches sources/*.yaml
manifest.json             # SHA-256 verified index of all available sources consumed by Chapter City
scripts/
  build-manifest.sh       # Recomputes manifest.json & SHA-256 digests from sources/*.yaml
sources/                  # Declarative schema_version: 1 YAML scanlator definitions (<id>.yaml)
```

## 🛠️ Adding or Updating a Source

1. Add or edit `sources/<id>.yaml`:
   - Filename `<id>.yaml` must match the top-level `id:` field.
   - File size must stay under **256 KiB** and follow Chapter City's `schema_version: 1` contract ([spec](https://github.com/ddervisis/ChapterCity/blob/main/docs/INDEXERS_AND_DOWNLOADS.md)).
2. Regenerate `manifest.json` so every SHA-256 digest matches the exact YAML file bytes:
   ```bash
   ./scripts/build-manifest.sh
   ```
3. Verify search, chapters, and page extraction live using **Settings → Indexers → Test Scraper** in Chapter City.
4. Open a pull request — `.github/workflows/validate.yml` verifies YAML validity and `manifest.json` SHA-256 integrity automatically.

## 📄 License

Licensed under the [GNU General Public License v3.0](LICENSE).
