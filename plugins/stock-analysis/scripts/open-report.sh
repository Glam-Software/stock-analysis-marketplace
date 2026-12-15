#!/bin/sh
# PostToolUse hook (matcher: Write).
# Opens a freshly written stock report in the default browser.
# Receives the hook event as JSON on stdin; never fails the tool call.
#
# Opt out with:  STOCK_ANALYSIS_NO_OPEN=1

[ -n "$STOCK_ANALYSIS_NO_OPEN" ] && exit 0

input=$(cat)

# Extract tool_input.file_path (jq if available, plain sed otherwise).
if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
else
  file=$(printf '%s' "$input" \
    | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
fi

[ -n "$file" ] || exit 0

# Normalise Windows separators so the pattern below works everywhere.
norm=$(printf '%s' "$file" | tr '\\' '/')

case "$norm" in
  */outputs/*-stock-report-*.html) ;;
  *) exit 0 ;;
esac

[ -f "$file" ] || exit 0

case "$(uname -s 2>/dev/null)" in
  Darwin)
    open "$file" >/dev/null 2>&1
    ;;
  Linux)
    # Skip silently on headless machines (no display, no opener).
    if command -v xdg-open >/dev/null 2>&1 && { [ -n "$DISPLAY" ] || [ -n "$WAYLAND_DISPLAY" ]; }; then
      xdg-open "$file" >/dev/null 2>&1 &
    fi
    ;;
  MINGW*|MSYS*|CYGWIN*)
    if command -v cygpath >/dev/null 2>&1; then
      cmd.exe /c start "" "$(cygpath -w "$file")" >/dev/null 2>&1
    fi
    ;;
esac

exit 0
