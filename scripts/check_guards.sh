#!/usr/bin/env bash
# Fails when a change adds an escape hatch without saying why.
#
# Agents sometimes "fix" a failing check by skipping a test or silencing the
# type checker or linter. Any added line containing one of the patterns below
# must also carry a `why:` comment, e.g.
#     x = thing()  # type: ignore[attr-defined]  why: stub missing upstream
#
# Usage: scripts/check_guards.sh [base-ref]   (default: origin/main, then main)
# Compares the working tree (committed and uncommitted changes) to the point
# where this branch left the base.
set -euo pipefail

base="${1:-origin/main}"
if ! git rev-parse --verify --quiet "$base" >/dev/null; then
    base="main"
fi
if ! git rev-parse --verify --quiet "$base" >/dev/null; then
    echo "guards: no base branch found, skipping"
    exit 0
fi

merge_base="$(git merge-base "$base" HEAD)"
pattern='pytest\.skip|pytest\.mark\.skip|xfail|type:[[:space:]]*ignore|noqa|@ts-ignore|@ts-expect-error|eslint-disable|\.only\(|it\.skip|describe\.skip|test\.skip'

added_lines() {
    # Lines added in tracked files since the merge base...
    git diff -U0 "$merge_base" -- . \
            ':(exclude)*.md' ':(exclude)scripts/check_guards.sh' \
        | grep -E '^\+[^+]' || true
    # ...plus every line of new files not yet added to git.
    git ls-files --others --exclude-standard -z -- . ':(exclude)*.md' \
        | xargs -0 -r grep -IHn '' || true
}

hits="$(added_lines | grep -E "$pattern" | grep -v 'why:' || true)"

if [[ -n "$hits" ]]; then
    echo "guards: these added lines skip a test or silence a check without a 'why:' comment:"
    echo "$hits"
    exit 1
fi
echo "guards: ok"
