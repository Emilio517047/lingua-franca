#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="oracle-database"
DB_USER="app_user"
DB_PASS="AppPass123"
DB_SERVICE="FREEPDB1"

echo "1. Starting Oracle Container via Docker Compose..."
docker compose up -d oracle-db

echo "2. Waiting for Oracle DB healthcheck to pass (this may take ~40s on first run)"
until [ "$(docker inspect -f '{{.State.Health.Status}}' "$CONTAINER_NAME" 2>/dev/null)" = "healthy" ]; do
    printf "."
    sleep 3
done
echo -e "\nOracle container is HEALTHY!"

echo "3. Testing SQL connection and privileges for '$DB_USER'..."
QUERY_RESULT=$(docker exec -i "$CONTAINER_NAME" sqlplus -s "${DB_USER}/${DB_PASS}@//localhost:1521/${DB_SERVICE}" <<EOF
SET HEADING OFF FEEDBACK OFF PAGESIZE 0
SELECT 'CONNECTED_AS_' || USER FROM DUAL;
EXIT;
EOF
)

CLEAN_RESULT=$(echo "$QUERY_RESULT" | tr -d '[:space:]')
if [ "$CLEAN_RESULT" == "CONNECTED_AS_APP_USER" ]; then
    echo "SUCCESS: Authenticated successfully as $DB_USER in $DB_SERVICE."
else
    echo "ERROR: Connection test failed. Output was: $QUERY_RESULT"
    exit 1
fi