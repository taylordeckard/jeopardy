#!/usr/bin/env bash
# Starts the server image with an empty database and checks the API.
# Usage: server/test-image.sh IMAGE
set -euo pipefail
image=${1:?usage: server/test-image.sh IMAGE}
cd "$(dirname "$0")/.."
id=jprdy-test-$$
port=${PORT:-13000}
trap 'docker rm -fv "$id" "$id-db" >/dev/null 2>&1; docker network rm "$id" >/dev/null' EXIT
docker network create "$id" >/dev/null
docker run -d --name "$id-db" --network "$id" -e POSTGRES_USER=jeopardy -e POSTGRES_DB=jeopardy -e POSTGRES_PASSWORD=test \
  -v "$PWD/postgres/setup/1_init_table.sql:/docker-entrypoint-initdb.d/1.sql:ro" postgres:18.7-alpine >/dev/null
docker run -d --name "$id" --network "$id" --read-only --cap-drop ALL -p "127.0.0.1:$port:3000" \
  -e PG_HOST="$id-db" -e PG_PASSWORD=test -e SESSION_PASSWORD=test-only-0123456789-0123456789-0123 "$image" >/dev/null
fail=0
check() { # name, expected text, curl arguments
  local out; out=$(curl -s -m 5 "${@:3}" || true)
  if grep -qF -- "$2" <<<"$out"; then echo "ok    $1"; else echo "FAIL  $1: ${out:0:200}"; fail=1; fi
}
url=http://localhost:$port
for _ in $(seq 40); do curl -s "$url/leaderboard" | grep -q totalRows && break; sleep 0.5; done
check "leaderboard reads the database" '"totalRows":0' "$url/leaderboard?page=0&limit=1"
check "register a player" ci_player -H 'content-type: application/json' -d '{"username":"ci_player"}' "$url/user/register"
check "games need a player" Forbidden "$url/lobby/games"
[[ $fail == 0 ]] || docker logs --tail 20 "$id"
exit $fail
