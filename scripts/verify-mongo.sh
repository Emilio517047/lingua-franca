# !/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="mongo-database"
DB_USER="app_user"
DB_PASS="AppPassword123"
DB_NAME="lingua_franca"

echo "1. Starting Mongo DB Container via Docker Compose..."
docker compose up -d mongo-db

echo "2. Waiting for Mongo DB healthcheck to pass (this may take ~40s on first run)"
until [ "$(docker inspect -f '{{.State.Health.Status}}' "$CONTAINER_NAME" 2>/dev/null)" = "healthy" ]; do
    printf "."
    sleep 3
done
echo -e "\nMongo DB container is HEALTHY!"

echo "3. Testing MongoDB connection and privileges for '$DB_USER'..."
QUERY_RESULT=$(docker exec -i "$CONTAINER_NAME" mongosh --quiet "mongodb://${DB_USER}:${DB_PASS}@localhost:27017/${DB_NAME}" <<EOF
const status = db.runCommand({ connectionStatus: 1 });
const user = status.authInfo.authenticatedUsers[0]?.user || "UNKNOWN";
print("CONNECTED_AS_" + user.toUpperCase());
EOF
)

CLEAN_RESULT=$(echo "$QUERY_RESULT" | tr -d '[:space:]')
if [ "$CLEAN_RESULT" == "CONNECTED_AS_APP_USER" ]; then
    echo "SUCCESS: Authenticated successfully as $DB_USER in $DB_NAME."
else
    echo "ERROR: Connection test failed. Output was: $QUERY_RESULT"
    exit 1
fi