#!/usr/bin/env bash
# Tags: no-fasttest

CUR_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=../shell_config.sh
. "$CUR_DIR"/../shell_config.sh

# The zero-level match of `**/` (matching zero directory components) must produce the same
# `_path` value as reading the same file through a pattern without a globstar, i.e. without a
# doubled slash where the globstar was.

dir="${CLICKHOUSE_DATABASE}"

rm -rf "${USER_FILES_PATH:?}/$dir"
mkdir -p "$USER_FILES_PATH/$dir/sub"

echo -e '0\t0' > "$USER_FILES_PATH/$dir/sub/data.tsv"

echo "_path via **/ zero-level match agrees with _path via a plain glob:"
${CLICKHOUSE_CLIENT} -q "
    SELECT (SELECT _path FROM file('$dir/sub/**/*.tsv', 'TSV', 'a UInt8, b UInt8')) =
           (SELECT _path FROM file('$dir/sub/*.tsv', 'TSV', 'a UInt8, b UInt8'))"

echo "filtering by the plain path must match the row read through **/:"
${CLICKHOUSE_CLIENT} -q "SELECT count() FROM file('$dir/sub/**/*.tsv', 'TSV', 'a UInt8, b UInt8') WHERE _path = '${USER_FILES_PATH}/$dir/sub/data.tsv'"

rm -rf "${USER_FILES_PATH:?}/$dir"
