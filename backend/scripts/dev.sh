#!/usr/bin/env bash
set -euo pipefail

nvm_script="${NVM_DIR:-/Users/ahmadbadshah/.nvm}/nvm.sh"
if [[ ! -s "$nvm_script" ]]; then
  echo "Node 24 is required. Install NVM or set NVM_DIR before running npm run dev." >&2
  exit 1
fi

# Firebase Admin requires Node 18+, and this project pins Node 24 in .nvmrc.
unset npm_config_prefix
source "$nvm_script"
nvm use 24 >/dev/null

# Start the Homebrew MongoDB installation when this project is configured to
# use its local development database. This keeps `npm run dev` as the only
# command needed after a reboot.
uses_local_mongodb=true
if [[ -f .env ]] && grep -q '^MONGO_URI=' .env; then
  if ! grep -Eq '^MONGO_URI=mongodb://(127\.0\.0\.1|localhost)(:|/)' .env; then
    uses_local_mongodb=false
  fi
fi

if [[ "$uses_local_mongodb" == true ]] &&
   ! lsof -nP -iTCP:27017 -sTCP:LISTEN >/dev/null 2>&1; then
  mongo_config=""
  for candidate in /opt/homebrew/etc/mongod.conf /usr/local/etc/mongod.conf /etc/mongod.conf; do
    if [[ -r "$candidate" ]]; then
      mongo_config="$candidate"
      break
    fi
  done

  if ! command -v mongod >/dev/null 2>&1 || [[ -z "$mongo_config" ]]; then
    echo "Local MongoDB is not available. Install mongodb-community or update MONGO_URI." >&2
    exit 1
  fi

  echo "Starting local MongoDB..."
  if ! mongod --config "$mongo_config" --fork; then
    echo "MongoDB failed to start. Check /usr/local/var/log/mongodb/mongo.log and available disk space." >&2
    exit 1
  fi
fi

exec ./node_modules/.bin/nodemon server.js
