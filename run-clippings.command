#!/bin/bash
# Double-click launcher: process YouTube clippings into staged wiki proposals.
#
# Scans Clippings/, hands READY clips to Claude to interpret and STAGE (dry-run
# only), then shows the diff and vault status. Nothing is ever applied here —
# review with `tools/wiki diff <slug>` and apply/discard yourself.
set -u
cd "$(dirname "$0")" || exit 1
# Finder launches .command files with a minimal PATH — make sure the usual
# CLI homes are on it so `claude` is found.
export PATH="$PATH:/usr/local/bin:/opt/homebrew/bin:$HOME/.local/bin:$HOME/.claude/local"

echo "════════════════════════════════════════════════════════"
echo "   Claude Resources — process clippings"
echo "════════════════════════════════════════════════════════"
echo

./tools/wiki process-clippings
rc=$?

if [ "$rc" -eq 3 ]; then
  if ! command -v claude >/dev/null 2>&1; then
    echo
    echo "ERROR: the 'claude' CLI is not on PATH from Finder's environment."
    echo "Open the vault in Claude Code and say 'process clippings' instead."
  else
    echo
    echo "────────────────────────────────────────────────────────"
    echo "  Handing READY clips to Claude to interpret & stage."
    echo "  This takes a few minutes. Dry-run only — NOTHING is"
    echo "  applied to the wiki by this window."
    echo "────────────────────────────────────────────────────────"
    echo
    claude -p "Follow the 'ingest from Clippings/ (process-clippings)' workflow in CLAUDE.md. Run './tools/wiki process-clippings'; for every clip marked READY, read it with './tools/wiki process-clippings --extract \"<filename>\"', interpret the transcript (thesis, key claims, actionable takeaways), read Index.md for related pages, and stage a proposal under .staging/<slug>/ containing: the Ingested/ snapshot (original clip content, schema frontmatter), new or updated Pages/ with cross-links, updated Index.md, _log_entry.md dated today, and _ingested_clippings.txt listing the clip filename. Then run './tools/wiki diff <slug>' so the full dry-run diff appears in your output, and end with './tools/wiki status'. NEVER run 'wiki apply' or 'wiki discard' — the human reviews and applies manually." \
      --allowedTools "Read,Glob,Grep,Write(.staging/**),Edit(.staging/**),Bash(./tools/wiki process-clippings:*),Bash(./tools/wiki diff:*),Bash(./tools/wiki status:*),Bash(./tools/wiki log:*)"
    crc=$?
    if [ "$crc" -ne 0 ]; then
      echo
      echo "Claude exited with code $crc — nothing was staged, or staging is partial."
      echo "Check '.staging/' and 'tools/wiki status' before trusting any proposal."
    fi
  fi
elif [ "$rc" -ne 0 ]; then
  echo
  echo "process-clippings failed (exit $rc) — nothing was handed to Claude."
fi

echo
echo "──────────────── current vault state ────────────────"
./tools/wiki status
echo
echo "To accept a proposal :  tools/wiki apply <slug> --yes"
echo "To reject a proposal :  tools/wiki discard <slug> --yes"
echo
read -n 1 -s -r -p "Done. Press any key to close this window… " || true
echo
