#!/usr/bin/env bash

set -euo pipefail

# Vite 8 requires Node 20.19+ (or 22.12+).  Load the project's compatible
# runtime so `npm run dev` works from a fresh terminal as well.
nvm_script="${NVM_DIR:-/Users/ahmadbadshah/.nvm}/nvm.sh"
if [[ -f "$nvm_script" ]]; then
  unset npm_config_prefix
  # shellcheck disable=SC1090
  source "$nvm_script"
  nvm use --silent 24
else
  echo "Node 24 via nvm is required to run the admin dashboard." >&2
  exit 1
fi

exec ./node_modules/.bin/vite "$@"
