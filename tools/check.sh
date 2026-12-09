#!/usr/bin/env bash
# Syntax gate for local use or CI. Installs nothing; set LUAU_ANALYZE to a
# luau-analyze binary (luau-lang/luau releases) to run the real check.
set -euo pipefail
cd "$(dirname "$0")/.."

LUAU_ANALYZE="${LUAU_ANALYZE:-luau-analyze}"
if ! command -v "$LUAU_ANALYZE" >/dev/null 2>&1; then
	echo "luau-analyze not found - skipping (install luau-lang/luau or JohnnyMorganz/luau-lsp)"
	exit 0
fi

fail=0
for f in saveinstance.luau saveinstance.lua loader.luau loader.lua examples/*.luau tests/*.luau; do
	out="$("$LUAU_ANALYZE" "$f" 2>&1 || true)"
	if echo "$out" | grep -qiE "SyntaxError|Unfinished|Malformed|Expected .* near"; then
		echo "FAIL: $f"
		echo "$out" | grep -iE "SyntaxError|Unfinished|Malformed|Expected .* near"
		fail=1
	else
		echo "OK: $f"
	fi
done
exit "$fail"
