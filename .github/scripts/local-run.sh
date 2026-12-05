#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
record=.github/local-runs/quality
suite=quality-v1
sha=$(git rev-parse --verify "${2:-HEAD}^{commit}")
# Include paths, modes and blob IDs. Exclude only the self-referential record.
digest=$(git ls-tree -rz --full-tree "$sha" | RECORD="$record" perl -0ne 'print unless /\t\Q$ENV{RECORD}\E\x00\z/' | git hash-object --stdin)
expected="$suite $digest"
case ${1:-} in
  run)
    [[ $sha == "$(git rev-parse HEAD)" ]]
    scratch=$(mktemp -d)
    trap 'rm -rf "$scratch"' EXIT
    git clone --quiet --no-local --no-checkout . "$scratch/source"
    git -C "$scratch/source" checkout --quiet --detach "$sha"
    (cd "$scratch/source" && bash .github/scripts/local-quality.sh)
    [[ $sha == "$(git rev-parse HEAD)" ]]
    mkdir -p "$(dirname "$record")"
    printf '%s\n' "$expected" > "$scratch/record"
    mv "$scratch/record" "$record"
    ;;
  verify)
    git show "$sha:$record" | cmp - <(printf '%s\n' "$expected")
    ;;
  *) echo 'usage: local-run.sh run|verify [commit]' >&2; exit 2 ;;
esac
