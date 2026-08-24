#!/usr/bin/env bash
# Tags: no-fasttest

CUR_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=../shell_config.sh
. "$CUR_DIR"/../shell_config.sh

# `_path` for a local IcebergLocal table must be an absolute path, so that filtering
# on the path a user reads elsewhere (e.g. from `file()`) actually matches a row.

TABLE="t_${CLICKHOUSE_DATABASE}"
TABLE_PATH="${USER_FILES_PATH}/${TABLE}/"

${CLICKHOUSE_CLIENT} --query "DROP TABLE IF EXISTS ${TABLE}"
${CLICKHOUSE_CLIENT} --query "
    CREATE TABLE ${TABLE} (id UInt64)
    ENGINE = IcebergLocal('${TABLE_PATH}', 'Parquet')
"

${CLICKHOUSE_CLIENT} --allow_insert_into_iceberg=1 --query "INSERT INTO ${TABLE} VALUES (1)"

DATA_PATH=$(${CLICKHOUSE_CLIENT} --query "SELECT _path FROM ${TABLE}")

echo "_path starts with the table's own directory:"
${CLICKHOUSE_CLIENT} --query "SELECT startsWith('${DATA_PATH}', '${TABLE_PATH}')"

echo "filtering by the exact path returned above matches the row:"
${CLICKHOUSE_CLIENT} --query "SELECT count() FROM ${TABLE} WHERE _path = '${DATA_PATH}'"

${CLICKHOUSE_CLIENT} --query "DROP TABLE IF EXISTS ${TABLE}"
rm -rf "${TABLE_PATH}"
