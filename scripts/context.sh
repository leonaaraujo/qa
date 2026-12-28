#!/usr/bin/env bash
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "GIT=no"; exit 0; }
cd "$root" || exit 1

# The key comes from the remote (same across clones and worktrees); without one, from the common git dir.
id=$(git config --get remote.origin.url | sed -E 's#^[a-z+]+://##; s#^[^/@]*@##; s#\.git/?$##')
[ -n "$id" ] || id=$(cd "$(git rev-parse --git-common-dir)" && pwd)
slug=$(basename "$id" | tr -c 'A-Za-z0-9._\n-' '-')
key="$slug-$(printf '%s' "$id" | cksum | cut -d' ' -f1)"

# Canonical location: `.agents/` (any agent that reads skills from `.agents/skills/`).
# The older `.claude/` location is still read when the new one has nothing, so existing setups keep working.
home_dir="$HOME/.agents/qa/projects/$key"
legacy_home_dir="$HOME/.claude/qa/projects/$key"
if command -v cygpath >/dev/null 2>&1; then
  home_dir=$(cygpath -m "$home_dir")
  legacy_home_dir=$(cygpath -m "$legacy_home_dir")
fi
project_config="$root/.agents/qa/qa.json"
local_config="$home_dir/qa.json"
legacy_project_config="$root/.claude/qa/qa.json"
legacy_local_config="$legacy_home_dir/qa.json"

# Precedence, last wins: personal (legacy, new), then project (legacy, new).
config=none
legacy=no
[ -f "$legacy_local_config" ] && config="$legacy_local_config" && legacy=yes
[ -f "$local_config" ] && config="$local_config" && legacy=no
[ -f "$legacy_project_config" ] && config="$legacy_project_config" && legacy=yes
[ -f "$project_config" ] && config="$project_config" && legacy=no

state="$home_dir/state.json"
state_read="$state"
[ -f "$state" ] || { [ -f "$legacy_home_dir/state.json" ] && state_read="$legacy_home_dir/state.json"; }

mkdir -p "$home_dir"

echo "GIT=yes"
echo "ROOT=$root"
echo "BRANCH=$(git branch --show-current)"
echo "CONFIG=$config"
echo "CONFIG_IS_LEGACY=$legacy"
echo "PROJECT_CONFIG=$project_config"
echo "LOCAL_CONFIG=$local_config"
echo "STATE=$state"
[ -f "$state_read" ] && echo "STATE_CONTENT=$(tr -d '\n' < "$state_read")"
echo "DEFAULT_BRANCH=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD | sed 's#^origin/##')"
echo "CANDIDATES:"
git for-each-ref --format='%(refname)' refs/heads refs/remotes/origin |
  sed -E 's#^refs/heads/##; s#^refs/remotes/origin/##' |
  grep -ixE 'develop|dev|development|homolog|approval|qa|stage|staging|prod|production|main|master' |
  sort -u
