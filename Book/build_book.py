#!/usr/bin/env python3
"""Build modern PDF and EPUB editions of Programming Shmorth & iSHMORTH."""

import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.join(ROOT, "build")
os.makedirs(OUT_DIR, exist_ok=True)

EPUB_PATH = os.path.join(OUT_DIR, "Programming-Shmorth-and-iSHMORTH.epub")
PDF_PATH = os.path.join(OUT_DIR, "Programming-Shmorth-and-iSHMORTH.pdf")
COMBINED_MD = os.path.join(OUT_DIR, "book-combined.md")
HTML_PATH = os.path.join(OUT_DIR, "book.html")
CSS_PDF_PATH = os.path.join(OUT_DIR, "style-pdf.css")
CSS_EPUB_PATH = os.path.join(OUT_DIR, "style-epub.css")

CHAPTER_FILES = [os.path.join(ROOT, "README.md")] + sorted(
    f for f in glob.glob(os.path.join(ROOT, "[0-9][0-9]-*.md"))
)

CALLOUT_META = {
    "NOTE": ("Note", "#2563eb", "#eff6ff"),
    "TIP": ("Tip", "#059669", "#ecfdf5"),
    "IMPORTANT": ("Important", "#7c3aed", "#f5f3ff"),
    "WARNING": ("Warning", "#d97706", "#fffbeb"),
    "CAUTION": ("Caution", "#dc2626", "#fef2f2"),
}


def transform_callouts(md: str) -> str:
    """Convert GitHub-style > [!KIND] blockquotes into clean styled HTML callout divs."""
    lines = md.splitlines()
    out = []
    i = 0
    while i < len(lines):
        m = re.match(r"^>\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*(.*)$", lines[i])
        if m:
            kind = m.group(1)
            label, _, _ = CALLOUT_META[kind]
            first_rest = m.group(2).strip()
            body_lines = []
            if first_rest:
                body_lines.append(first_rest)
            i += 1
            while i < len(lines) and lines[i].startswith(">"):
                content = re.sub(r"^>\s?", "", lines[i])
                body_lines.append(content)
                i += 1
            cls = kind.lower()
            out.append(f'<div class="callout callout-{cls}" markdown="1">')
            out.append(f'<div class="callout-title">{label}</div>')
            out.append("")
            out.extend(body_lines)
            out.append("")
            out.append("</div>")
            out.append("")
        else:
            out.append(lines[i])
            i += 1
    return "\n".join(out)


def build_combined_markdown() -> str:
    parts = []
    for idx, path in enumerate(CHAPTER_FILES):
        with open(path, "r", encoding="utf-8") as fh:
            text = fh.read().strip()

        # Convert .md chapter links to plain text / avoid dead relative file links in PDF/EPUB
        text = re.sub(r"\]\(\d{2}-[a-z0-9-]+\.md\)", "]()", text)
        text = re.sub(r"\[([^\]]+)\]\(\)", r"\1", text)

        # Convert GitHub-style callouts
        text = transform_callouts(text)

        # For README.md (Preface/TOC), demote H1 slightly or keep cleanly as preface
        if idx == 0:
            text = re.sub(
                r"^# Programming Shmorth & iSHMORTH\s*\n",
                "# Preface & How to Read This Book\n\n",
                text,
            )

        parts.append(text)

    combined = "\n\n---\n\n".join(parts) + "\n"
    with open(COMBINED_MD, "w", encoding="utf-8") as fh:
        fh.write(combined)
    return combined


PDF_CSS = """
@page {
  size: letter;
  margin: 0.72in 0.68in 0.78in 0.68in;
  @top-left {
    content: "Programming Shmorth & iSHMORTH";
    font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
    font-size: 7.5pt;
    color: #94a3b8;
    letter-spacing: 0.03em;
  }
  @top-right {
    content: "Complete Guide & Reference";
    font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
    font-size: 7.5pt;
    color: #94a3b8;
  }
  @bottom-center {
    content: counter(page);
    font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
    font-size: 8.5pt;
    color: #64748b;
  }
}

@page :first {
  margin: 0;
  @top-left { content: none; }
  @top-right { content: none; }
  @bottom-center { content: none; }
}

* { box-sizing: border-box; }

body {
  font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", Arial, sans-serif;
  font-size: 9.8pt;
  line-height: 1.56;
  color: #1e293b;
  margin: 0;
  padding: 0;
  -webkit-print-color-adjust: exact;
  print-color-adjust: exact;
}

/* Cover page */
header#title-block-header {
  height: 11in;
  width: 8.5in;
  padding: 1.35in 0.95in 0.95in 0.95in;
  display: flex;
  flex-direction: column;
  justify-content: center;
  background: linear-gradient(155deg, #0f172a 0%, #1e293b 62%, #1d4ed8 100%);
  color: #f8fafc;
  page-break-after: always;
  break-after: page;
  position: relative;
}

header#title-block-header::before {
  content: "COMPLETE GUIDE & REFERENCE MANUAL";
  font-size: 8.5pt;
  font-weight: 700;
  letter-spacing: 0.18em;
  color: #93c5fd;
  margin-bottom: 20px;
}

header#title-block-header h1.title {
  font-size: 38pt;
  font-weight: 800;
  line-height: 1.1;
  letter-spacing: -0.025em;
  color: #ffffff;
  margin: 0 0 18px 0;
  border: none;
  padding: 0;
}

header#title-block-header p.subtitle {
  font-size: 14pt;
  font-weight: 400;
  line-height: 1.45;
  color: #cbd5e1;
  margin: 0 0 36px 0;
  max-width: 5.8in;
}

header#title-block-header p.author {
  font-size: 11pt;
  font-weight: 600;
  color: #e2e8f0;
  margin: 0;
  padding-top: 24px;
  border-top: 2px solid rgba(147, 197, 253, 0.45);
  max-width: 3.4in;
}

header#title-block-header p.date {
  font-size: 9.5pt;
  color: #94a3b8;
  margin: 6px 0 0 0;
}

/* Table of Contents */
nav#TOC {
  page-break-after: always;
  break-after: page;
}

nav#TOC::before {
  content: "Contents";
  display: block;
  font-size: 22pt;
  font-weight: 800;
  color: #0f172a;
  letter-spacing: -0.02em;
  margin: 0 0 14px 0;
  padding-bottom: 8px;
  border-bottom: 2px solid #2563eb;
}

nav#TOC ul {
  list-style: none;
  padding-left: 0;
  margin: 0;
}

nav#TOC > ul > li {
  margin-top: 8px;
  margin-bottom: 2px;
}

nav#TOC > ul > li > a {
  font-weight: 700;
  font-size: 9.5pt;
  color: #0f172a;
  text-decoration: none;
}

nav#TOC > ul > li > ul {
  padding-left: 14px;
  margin-top: 2px;
}

nav#TOC > ul > li > ul > li > a {
  font-weight: 400;
  font-size: 8.3pt;
  color: #475569;
  text-decoration: none;
}

/* Headings */
h1 {
  font-size: 20pt;
  font-weight: 800;
  line-height: 1.2;
  letter-spacing: -0.02em;
  color: #0f172a;
  margin: 0 0 12px 0;
  padding-bottom: 8px;
  border-bottom: 2.5px solid #2563eb;
  page-break-before: always;
  break-before: page;
}

h2 {
  font-size: 13.5pt;
  font-weight: 700;
  color: #1e293b;
  margin: 22px 0 8px 0;
  padding-bottom: 3px;
  border-bottom: 1px solid #e2e8f0;
  page-break-after: avoid;
  break-after: avoid;
}

h3 {
  font-size: 10.8pt;
  font-weight: 700;
  color: #1d4ed8;
  margin: 15px 0 5px 0;
  page-break-after: avoid;
  break-after: avoid;
}

h4 {
  font-size: 9.8pt;
  font-weight: 700;
  color: #334155;
  margin: 12px 0 4px 0;
  page-break-after: avoid;
  break-after: avoid;
}

p {
  margin: 0 0 8px 0;
}

a {
  color: #1d4ed8;
  text-decoration: none;
}

ul, ol {
  margin: 4px 0 10px 0;
  padding-left: 20px;
}

li {
  margin-bottom: 3px;
}

hr {
  border: none;
  border-top: 1px solid #e2e8f0;
  margin: 16px 0;
}

/* Inline code & code blocks */
code {
  font-family: "SF Mono", "JetBrains Mono", Menlo, Monaco, Consolas, monospace;
  font-size: 8.3pt;
  background: #f1f5f9;
  color: #0f172a;
  padding: 1px 4px;
  border-radius: 3px;
}

pre {
  background: #f8fafc;
  border: 1px solid #cbd5e1;
  border-left: 3.5px solid #2563eb;
  border-radius: 5px;
  padding: 9px 11px;
  margin: 9px 0 11px 0;
  overflow-x: hidden;
  white-space: pre-wrap;
  word-break: break-word;
  page-break-inside: avoid;
  break-inside: avoid;
}

pre code {
  background: transparent;
  padding: 0;
  font-size: 7.9pt;
  line-height: 1.45;
  color: #0f172a;
}

/* Tables */
table {
  width: 100%;
  border-collapse: collapse;
  margin: 10px 0 14px 0;
  font-size: 8.1pt;
  line-height: 1.38;
  table-layout: auto;
}

thead {
  display: table-header-group;
}

tr {
  page-break-inside: avoid;
  break-inside: avoid;
}

th {
  background: #0f172a;
  color: #f8fafc;
  font-weight: 700;
  text-align: left;
  padding: 6px 8px;
  border: 1px solid #0f172a;
  font-size: 7.9pt;
}

td {
  padding: 5px 8px;
  border: 1px solid #e2e8f0;
  vertical-align: top;
  word-break: break-word;
}

tbody tr:nth-child(even) {
  background: #f8fafc;
}

td code {
  font-size: 7.6pt;
  background: #eff6ff;
  color: #1e3a8a;
  padding: 0.5px 3px;
}

/* Blockquotes & Callouts */
blockquote {
  margin: 10px 0;
  padding: 8px 12px;
  border-left: 3.5px solid #94a3b8;
  background: #f8fafc;
  color: #334155;
  border-radius: 0 5px 5px 0;
  page-break-inside: avoid;
  break-inside: avoid;
}

blockquote p:last-child {
  margin-bottom: 0;
}

.callout {
  margin: 11px 0;
  padding: 9px 13px;
  border-left: 4px solid #2563eb;
  background: #eff6ff;
  border-radius: 0 6px 6px 0;
  page-break-inside: avoid;
  break-inside: avoid;
}

.callout-title {
  font-size: 7.5pt;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  margin-bottom: 3px;
  color: #1d4ed8;
}

.callout p:last-child { margin-bottom: 0; }
.callout-tip { border-left-color: #059669; background: #ecfdf5; }
.callout-tip .callout-title { color: #047857; }
.callout-important { border-left-color: #7c3aed; background: #f5f3ff; }
.callout-important .callout-title { color: #6d28d9; }
.callout-warning { border-left-color: #d97706; background: #fffbeb; }
.callout-warning .callout-title { color: #b45309; }
.callout-caution { border-left-color: #dc2626; background: #fef2f2; }
.callout-caution .callout-title { color: #b91c1c; }
"""

EPUB_CSS = """
body {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Georgia, serif;
  line-height: 1.55;
  color: #1e293b;
  margin: 0;
  padding: 0 0.5em;
}

h1 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
  font-size: 1.65em;
  font-weight: 800;
  color: #0f172a;
  border-bottom: 2px solid #2563eb;
  padding-bottom: 0.25em;
  margin-top: 0.6em;
}

h2 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
  font-size: 1.25em;
  font-weight: 700;
  color: #1e293b;
  border-bottom: 1px solid #e2e8f0;
  padding-bottom: 0.15em;
  margin-top: 1.3em;
}

h3 {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
  font-size: 1.05em;
  font-weight: 700;
  color: #1d4ed8;
  margin-top: 1.1em;
}

code {
  font-family: "SF Mono", Menlo, Consolas, monospace;
  font-size: 0.88em;
  background: #f1f5f9;
  padding: 0.08em 0.28em;
  border-radius: 3px;
}

pre {
  font-family: "SF Mono", Menlo, Consolas, monospace;
  font-size: 0.8em;
  line-height: 1.45;
  background: #f8fafc;
  border: 1px solid #cbd5e1;
  border-left: 3px solid #2563eb;
  border-radius: 4px;
  padding: 0.7em 0.9em;
  overflow-x: auto;
  white-space: pre-wrap;
  word-break: break-word;
}

pre code {
  background: transparent;
  padding: 0;
}

table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.82em;
  margin: 0.9em 0;
}

th {
  background: #0f172a;
  color: #ffffff;
  text-align: left;
  padding: 0.4em 0.55em;
  border: 1px solid #0f172a;
}

td {
  padding: 0.35em 0.55em;
  border: 1px solid #cbd5e1;
  vertical-align: top;
}

tr:nth-child(even) td {
  background: #f8fafc;
}

blockquote {
  border-left: 3px solid #94a3b8;
  background: #f8fafc;
  margin: 0.9em 0;
  padding: 0.5em 0.9em;
  color: #334155;
}

.callout {
  border-left: 4px solid #2563eb;
  background: #eff6ff;
  margin: 0.9em 0;
  padding: 0.6em 0.9em;
  border-radius: 0 5px 5px 0;
}

.callout-title {
  font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
  font-size: 0.78em;
  font-weight: 800;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: #1d4ed8;
  margin-bottom: 0.25em;
}

.callout-tip { border-left-color: #059669; background: #ecfdf5; }
.callout-tip .callout-title { color: #047857; }
.callout-important { border-left-color: #7c3aed; background: #f5f3ff; }
.callout-important .callout-title { color: #6d28d9; }
.callout-warning { border-left-color: #d97706; background: #fffbeb; }
.callout-warning .callout-title { color: #b45309; }
.callout-caution { border-left-color: #dc2626; background: #fef2f2; }
.callout-caution .callout-title { color: #b91c1c; }
"""


def run(cmd):
    print(">", " ".join(cmd))
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print("STDOUT:", res.stdout, file=sys.stderr)
        print("STDERR:", res.stderr, file=sys.stderr)
        sys.exit(res.returncode)
    return res


def main():
    print(f"Combining {len(CHAPTER_FILES)} chapters...")
    build_combined_markdown()

    with open(CSS_PDF_PATH, "w", encoding="utf-8") as fh:
        fh.write(PDF_CSS)
    with open(CSS_EPUB_PATH, "w", encoding="utf-8") as fh:
        fh.write(EPUB_CSS)

    # 1. Build EPUB 3
    run([
        "pandoc",
        COMBINED_MD,
        "-f", "markdown+markdown_in_html_blocks+pipe_tables+fenced_code_blocks+backtick_code_blocks",
        "-t", "epub3",
        "-o", EPUB_PATH,
        "--toc",
        "--toc-depth=2",
        "--split-level=1",
        f"--css={CSS_EPUB_PATH}",
        "--metadata", "title=Programming Shmorth & iSHMORTH",
        "--metadata", "subtitle=The Complete Guide & Reference Manual — From Stack Fundamentals to Native iOS Apps & VM Internals",
        "--metadata", "author=iSHMORTH Project",
        "--metadata", "lang=en-US",
        "--metadata", "date=December 2026",
    ])

    # 2. Build standalone HTML for PDF rendering
    run([
        "pandoc",
        COMBINED_MD,
        "-f", "markdown+markdown_in_html_blocks+pipe_tables+fenced_code_blocks+backtick_code_blocks",
        "-t", "html5",
        "-s",
        "--embed-resources",
        "--toc",
        "--toc-depth=2",
        f"--css={CSS_PDF_PATH}",
        "--metadata", "title=Programming Shmorth & iSHMORTH",
        "--metadata", "subtitle=The Complete Guide & Reference Manual — From Stack Fundamentals to Native iOS Apps & VM Internals",
        "--metadata", "author=iSHMORTH Project",
        "--metadata", "date=December 2026",
        "-o", HTML_PATH,
    ])

    # 3. Render modern PDF via headless Google Chrome
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    run([
        chrome,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        f"--print-to-pdf={PDF_PATH}",
        "--no-pdf-header-footer",
        f"file://{HTML_PATH}",
    ])

    epub_mb = os.path.getsize(EPUB_PATH) / (1024 * 1024)
    pdf_mb = os.path.getsize(PDF_PATH) / (1024 * 1024)
    print(f"\nDone!")
    print(f"  EPUB: {EPUB_PATH} ({epub_mb:.2f} MB)")
    print(f"  PDF:  {PDF_PATH} ({pdf_mb:.2f} MB)")


if __name__ == "__main__":
    main()
