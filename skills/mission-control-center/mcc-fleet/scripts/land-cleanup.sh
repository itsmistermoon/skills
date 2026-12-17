#!/usr/bin/env bash
# Check that a clean worktree's changes landed; cleanup remains with its owner.
set -euo pipefail
wt=$(cd "$1" && pwd -P)
branch=${2:-main}
branch=${branch#origin/}
base=origin/$branch
git -C "$wt" fetch origin "$branch:refs/remotes/origin/$branch"
if [ -n "$(git -C "$wt" status --porcelain)" ]; then
  echo "worktree has uncommitted changes; nothing touched" >&2; exit 1
fi
# Landed when merging changes nothing in base. If base later touched the same lines
# (the branch arrived squashed inside another), the merge conflicts: then check that
# the branch's whole diff is already in base by reverse-applying it to base's tree.
landed() {
  merged=$(git -C "$wt" merge-tree --write-tree "$base" HEAD 2>/dev/null) &&
    [ "$merged" = "$(git -C "$wt" rev-parse "$base^{tree}")" ] && return 0
  local index; index=$(mktemp)
  GIT_INDEX_FILE=$index git -C "$wt" read-tree "$base"
  git -C "$wt" diff --binary "$(git -C "$wt" merge-base "$base" HEAD)" HEAD |
    GIT_INDEX_FILE=$index git -C "$wt" apply --cached --reverse --check 2>/dev/null
  local ok=$?; rm -f "$index"; return $ok
}
if ! landed; then
  echo "branch has changes missing from $base; nothing touched" >&2; exit 1
fi
echo "branch landed in $base; follow the backend cleanup procedure"
