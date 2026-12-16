#!/usr/bin/env bash
# Exercises make-proof.sh against real git history: green, failing test, broken build, migration change.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); fail=0
check() { if grep -qF -- "$2" "$3"; then echo "ok   $1"; else echo "FAIL $1: expected '$2'"; cat "$3"; fail=1; fi; }
absent() { if grep -qF -- "$2" "$3"; then echo "FAIL $1: unexpected '$2'"; fail=1; else echo "ok   $1"; fi; }

W=$(mktemp -d); cp -r "$ROOT/src" "$ROOT/tests" "$ROOT/global.json" "$ROOT/scripts" "$W/"; cd "$W"
git init -q; git config user.email t@t; git config user.name t
dotnet new sln -n S >/dev/null 2>&1 || true
dotnet sln add src/Orders/Orders.csproj tests/Orders.Tests/Orders.Tests.csproj >/dev/null
dotnet restore --use-lock-file >/dev/null 2>&1
git add -A; git commit -qm base; BASE=$(git rev-parse HEAD)

mkdir -p src/Orders/Migrations; echo "// m" > src/Orders/Migrations/001_add.cs
git add -A; git commit -qm green; HEAD=$(git rev-parse HEAD)
scripts/make-proof.sh "$HEAD" "$BASE" green.md; rc=$?
check "green: commit is bound"        "**Commit:** \`$HEAD\`" green.md
check "green: tests passed"           "Test suite: passed" green.md
check "green: migration listed"       "src/Orders/Migrations/001_add.cs" green.md
check "green: exit code 0"            "" green.md; [ $rc -eq 0 ] && echo "ok   green: exit 0" || { echo "FAIL green exit $rc"; fail=1; }

sed -i 's/unit \* qty/unit + qty/' src/Orders/Pricing.cs
git add -A; git commit -qm broken-logic; HEAD2=$(git rev-parse HEAD)
scripts/make-proof.sh "$HEAD2" "$BASE" red.md; rc=$?
check "red: failing test is reported" "Test suite: FAILED" red.md
absent "red: never says tests passed" "Test suite: passed" red.md
[ $rc -ne 0 ] && echo "ok   red: non-zero exit" || { echo "FAIL red exit 0"; fail=1; }

echo "this does not compile" >> src/Orders/Pricing.cs
git add -A; git commit -qm broken-build; HEAD3=$(git rev-parse HEAD)
scripts/make-proof.sh "$HEAD3" "$BASE" broken.md; rc=$?
check "broken: build failure"         "Release build: FAILED" broken.md
check "broken: tests not run"         "Test suite: not run" broken.md
exit $fail
