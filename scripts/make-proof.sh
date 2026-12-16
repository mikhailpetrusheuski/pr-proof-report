#!/usr/bin/env bash
# Writes a commit-bound proof report. Every status comes from a real exit code;
# a step that did not run is reported as "not run", never as passed.
# Usage: make-proof.sh <head-sha> <base-sha> <output.md>
set -u
HEAD_SHA="$1"; BASE_SHA="$2"; OUT="$3"

status() { if [ "$1" = "skip" ]; then echo "not run"; elif [ "$1" -eq 0 ]; then echo "passed"; else echo "FAILED (exit $1)"; fi; }

restore=skip; build=skip; tests=skip
dotnet restore --locked-mode >restore.log 2>&1; restore=$?
if [ "$restore" -eq 0 ]; then
  dotnet build --no-restore --configuration Release >build.log 2>&1; build=$?
fi
if [ "$build" != "skip" ] && [ "$build" -eq 0 ]; then
  dotnet test --no-build --configuration Release >test.log 2>&1; tests=$?
fi

changed=$(git diff --name-only "$BASE_SHA" "$HEAD_SHA" | grep -E '(Migrations/|openapi|swagger|PublicAPI)' || true)

{
  echo "# .NET verification"
  echo
  echo "**Commit:** \`$HEAD_SHA\`"
  echo
  echo "## Automated evidence"
  echo "- Locked restore: $(status $restore)"
  echo "- Release build: $(status $build)"
  echo "- Test suite: $(status $tests)"
  echo
  echo "## Changed migrations and contracts (filename policy only)"
  if [ -n "$changed" ]; then echo "$changed" | sed 's/^/- `/; s/$/`/'; else echo "- None matched the filename policy"; fi
  echo
  echo "## Not verified by this report"
  echo "- Behavioral compatibility and rollback safety."
  echo "- API and OpenAPI contents: only changed file names are listed."
} > "$OUT"

# The report is evidence, not the gate: exit non-zero when a check failed so the job shows it too.
[ "$restore" = 0 ] && [ "$build" = 0 ] && [ "$tests" = 0 ]
