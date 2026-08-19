#!/usr/bin/env python3
"""Render README.md into a self-contained, browsable HTML preview.

This is the "app" for a documentation repo: it turns the Markdown book into a
styled HTML page (with a table of contents and syntax highlighting) so the
rendered result can be reviewed in a browser. Output is written to
.cursor/build/index.html.
"""
from __future__ import annotations

import pathlib

import markdown
from pygments.formatters import HtmlFormatter

REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = REPO_ROOT / "README.md"
OUT_DIR = REPO_ROOT / ".cursor" / "build"
OUT_FILE = OUT_DIR / "index.html"

PAGE_TEMPLATE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>The Book of Secret Knowledge - Preview</title>
<style>
  body {{ margin: 0; background: #0d1117; color: #c9d1d9;
         font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; }}
  .wrap {{ max-width: 980px; margin: 0 auto; padding: 32px 24px 96px; }}
  .banner {{ background: #161b22; border: 1px solid #30363d; border-radius: 8px;
             padding: 12px 16px; margin-bottom: 24px; font-size: 14px; color: #8b949e; }}
  a {{ color: #58a6ff; text-decoration: none; }}
  a:hover {{ text-decoration: underline; }}
  h1, h2, h3, h4 {{ border-bottom: 1px solid #21262d; padding-bottom: .3em; color: #f0f6fc; }}
  code {{ background: #161b22; padding: .2em .4em; border-radius: 6px; font-size: 85%; }}
  pre {{ background: #161b22; padding: 16px; border-radius: 6px; overflow: auto; }}
  pre code {{ background: transparent; padding: 0; }}
  img {{ max-width: 100%; }}
  table {{ border-collapse: collapse; }}
  th, td {{ border: 1px solid #30363d; padding: 6px 13px; }}
  {pygments_css}
</style>
</head>
<body>
  <div class="wrap">
    <div class="banner">Local preview rendered by <code>.cursor/scripts/build-preview.py</code> &mdash; source: <code>README.md</code></div>
    {body}
  </div>
</body>
</html>
"""


def main() -> None:
    text = SOURCE.read_text(encoding="utf-8")
    md = markdown.Markdown(
        extensions=[
            "extra",
            "sane_lists",
            "toc",
            "codehilite",
            "pymdownx.tilde",
        ],
        extension_configs={"codehilite": {"guess_lang": False}},
    )
    body = md.convert(text)
    pygments_css = HtmlFormatter(style="monokai").get_style_defs(".codehilite")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    OUT_FILE.write_text(
        PAGE_TEMPLATE.format(body=body, pygments_css=pygments_css),
        encoding="utf-8",
    )
    print(f"Rendered {SOURCE.name} -> {OUT_FILE} ({OUT_FILE.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
