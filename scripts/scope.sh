#!/usr/bin/env bash
base=${1:?usage: scope.sh <base-branch>}
base=${base#origin/}
root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1
git() { command git -c core.quotepath=off "$@"; }

if git remote get-url origin >/dev/null 2>&1; then
  GIT_TERMINAL_PROMPT=0 git fetch origin "$base" --quiet 2>/dev/null ||
    echo "WARNING: fetch of '$base' failed; the ref may be outdated"
fi

if git rev-parse --verify --quiet "refs/remotes/origin/$base" >/dev/null; then
  ref="origin/$base"
elif git rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
  ref="$base"
  echo "WARNING: '$base' only exists locally"
else
  echo "ERROR: base branch '$base' not found" >&2
  exit 1
fi

mb=$(git merge-base "$ref" HEAD) || { echo "ERROR: no common ancestor with $ref (shallow clone?)" >&2; exit 1; }

echo "REF=$ref ($(git log -1 --format='%h %s' "$ref"))"
echo "MERGE_BASE=$(git rev-parse --short "$mb")"
echo "COMMITS=$(git rev-list --count "$mb..HEAD")"
echo "BEHIND=$(git rev-list --count "HEAD..$ref")"

echo "--- committed (status, file)"
git diff --name-status "$mb" HEAD
echo "--- working tree (status, file)"
git diff --name-status HEAD
echo "--- untracked"
git ls-files --others --exclude-standard
echo "--- files to review"
{
  git diff --name-only --diff-filter=ACMR "$mb"
  git ls-files --others --exclude-standard
} | sort -u
