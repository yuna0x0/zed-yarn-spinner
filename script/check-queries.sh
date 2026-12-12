#!/bin/sh
# Parses the example files and compiles every query file against the grammar
# revision named in extension.toml.
#
# Needs git, a C compiler and the tree-sitter CLI. Set GRAMMAR_DIR to use a
# local checkout of the grammar.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)

field() {
    sed -n "/^\[grammars\.yarn_spinner\]/,/^\[language_servers/s/^$1 = \"\(.*\)\"/\1/p" "$root/extension.toml"
}

grammar=${GRAMMAR_DIR:-}
if [ -z "$grammar" ]; then
    grammar=$(mktemp -d)
    trap 'rm -rf "$grammar"' EXIT
    git -C "$grammar" init --quiet
    git -C "$grammar" fetch --quiet --depth 1 "$(field repository)" "$(field rev)"
    git -C "$grammar" checkout --quiet FETCH_HEAD
fi

cd "$grammar"
status=0

for example in "$root"/examples/*.yarn; do
    if tree-sitter parse --quiet "$example" >/dev/null 2>&1; then
        echo "ok    parse $(basename "$example")"
    else
        echo "FAIL  parse $(basename "$example")"
        status=1
    fi
done

for query in "$root"/languages/yarn-spinner/*.scm; do
    if tree-sitter query "$query" "$root"/examples/*.yarn >/dev/null; then
        echo "ok    query $(basename "$query")"
    else
        echo "FAIL  query $(basename "$query")"
        status=1
    fi
done

exit $status
