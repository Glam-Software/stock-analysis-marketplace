---
name: stock-report
description: Generate an HTML report on the recent developments of a company, identified by name or ticker symbol, covering product/service news, management team news, recent financial reports, and analyst reports. Use this skill whenever the user asks about a company or a stock, mentions a ticker symbol, asks to analyze a company or stock, or asks for a report, briefing, or update on a company's recent news, earnings, management, or analyst views. Also invoked directly with /stock-analysis:stock-report <company or ticker>.
argument-hint: <company name or ticker symbol>
allowed-tools: WebSearch, WebFetch, Write
---

# Stock Report

Generate a stock report on recent developments for the company the user named. If invoked as `/stock-analysis:stock-report`, the company is: **$ARGUMENTS**. If the skill activated from a normal request, take the company or ticker from the user's message.

## Step 0: Identify the company

- If no company or ticker can be determined, ask the user for one and stop.
- Resolve the input to a single company: full legal name, ticker, and exchange. If the input is ambiguous (e.g. a ticker that exists on several exchanges, or a name shared by several companies), state which one you chose and why, and mention the alternatives in one line.
- If the company is private or not publicly traded, say so, and adapt the report: skip analyst ratings and price data, and use funding rounds and published financials where available.
- If the user asked a narrow question about a company (e.g. "what's Tesla's P/E?") rather than for a report, answer it directly and offer the full report instead of generating it unprompted.

## Step 1: Research

Use WebSearch and WebFetch. Prefer primary and reputable sources: the company's investor relations site and press releases, SEC filings (10-K, 10-Q, 8-K) or the local equivalent, and established financial news outlets. Focus on the **last 90 days** unless an older item is still clearly material. Run the four research areas independently (in parallel where possible).

### 1. Product or service news
Launches, discontinuations, major updates, partnerships, contracts, regulatory approvals or setbacks, recalls, notable customer wins or losses, M&A.

### 2. Management team news
Executive appointments, departures and reshuffles, board changes, insider buying or selling, notable statements by the CEO/CFO, activist investor involvement, legal or governance issues.

### 3. Recent financial reports
The most recent quarterly and annual results: revenue, net income, EPS, margins, free cash flow, and guidance. Compare against prior-year period and against consensus expectations (beat / miss / in line). Note the date of the report and the date of the next scheduled earnings release if known. Mention dividends, buybacks, debt or liquidity changes where relevant.

### 4. Analyst reports
Recent rating changes (upgrades/downgrades), price targets (range and average/median if available), the consensus rating, and the main bull and bear arguments with the firms that make them.

## Step 2: Write the report

The report is a single self-contained **HTML file** (see Step 3). Use exactly this section structure and order; the outline below is shown in Markdown for brevity, so render each part as the matching HTML element (`h1`, `h2`, `ul`/`li`, `table`, `a`, `em`, `strong`):

```
# <Company name> (<TICKER>, <Exchange>) — Stock Report
*Generated <today's date>. Covers roughly the last 90 days.*

## Snapshot
2–4 sentences: what the company does and the single most important recent development.

## 1. Product / Service News
- **<date>** — <headline-level summary> ([source](url))

## 2. Management Team News
- **<date>** — <summary> ([source](url))

## 3. Recent Financial Reports
| Metric | Latest period | Prior-year period | vs. consensus |
|---|---|---|---|
(fill in what is available; use "n/a" where it isn't)

Short commentary: guidance, trends, and the next earnings date.

## 4. Analyst Reports
- Consensus rating and price target range
- **<date>** — <Firm>: <rating / target> — <rationale> ([source](url))

## Key Takeaways
- Up to 5 bullets: tailwinds, risks, and what to watch next.

## Sources & Caveats
List any gaps (e.g. "no analyst data found", "figures from secondary source").
```

## Rules

- **Never invent data.** If something cannot be found or verified, write "No recent information found" for that section rather than guessing. Do not fill tables with figures from memory.
- Every factual item needs a date and a source link. Order items newest first.
- Flag conflicting figures between sources instead of silently picking one.
- Keep each bullet to one or two sentences. Be neutral and factual; report analyst opinions as opinions attributed to a named firm.
- Do not give personalized investment advice. End the report with this line: *This report is informational only and is not investment advice.*

## Step 3: Save the report as HTML

- Write the report to an HTML file in the `outputs/` folder of the current working directory (`outputs/<file name>`). The Write tool creates the folder if it does not exist; never write the report outside `outputs/`. File name: `<company-name>-<ticker>-stock-report-<YYYY-MM-DD>.html`, lowercase, words separated by hyphens (e.g. `outputs/nvidia-nvda-stock-report-2026-12-15.html`). Keep the `-stock-report-` part and the `.html` extension exactly: the plugin's hook relies on it.
- The file must be a complete, valid document: `<!DOCTYPE html>`, `<html lang="en">`, `<meta charset="utf-8">`, a viewport meta tag, and a `<title>` matching the report heading.
- Self-contained: put all styling in a single inline `<style>` block. No external CSS, fonts, scripts, or images, and no JavaScript.
- Styling: clean, readable single column (max width around 900px), system font stack, styled tables with visible borders and header row, support for both light and dark mode via `prefers-color-scheme`, and a print-friendly layout (`@media print`).
- Show each item's date in bold. Render the source links as `<a href="..." target="_blank" rel="noopener noreferrer">`. Make the beat / miss / in-line labels in the financial table visually distinct but never rely on color alone (keep the text label).
- Escape `&`, `<` and `>` in all text taken from sources. Never paste raw page content or markup from search results into the file.
- The plugin's hook opens the saved report in the user's browser automatically. Do not try to open it yourself.
- After saving, tell the user the full path of the file and give a 3–5 line summary of the key findings in the chat. Do not repeat the whole report in chat.
