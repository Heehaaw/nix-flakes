#!/usr/bin/env bash

set -euo pipefail

flake_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
metadata_file="$flake_root/metadata.json"

# Same Sparkle feed the app's own updater reads (SUFeedURL in BetterTouchTool.app's Info.plist).
# It can lag appcast_manual.xml (the Homebrew livecheck feed) by days; that lag is the vendor's
# auto-update rollout, so track it instead of the newest manual download.
appcast="$(curl -fsSL 'https://updates.folivora.ai/appcast.xml')"

extract() {
  local pattern="$1"

  if [[ $appcast =~ $pattern ]]; then
    printf '%s' "${BASH_REMATCH[1]}"
  fi
}

version="$(extract 'sparkle:shortVersionString="([^"]+)"')"
build="$(extract 'sparkle:version="([^"]+)"')"
minimum_system_version="$(extract '<sparkle:minimumSystemVersion>([^<]+)</sparkle:minimumSystemVersion>')"
# The zip's build suffix can differ from sparkle:version (6.1230 shipped as -2026120904 with
# sparkle:version 2026120903), so take the file name from the enclosure instead of building it.
enclosure_url="$(extract 'url="([^"]+\.zip)"')"
file_name="${enclosure_url##*/}"

if [ -z "$version" ] || [ -z "$build" ] || [ -z "$file_name" ]; then
  echo "Unable to determine the BetterTouchTool version from the appcast" >&2
  exit 1
fi

if [ -f "$metadata_file" ] \
  && [ "$(jq -r '.version // empty' "$metadata_file")" = "$version" ] \
  && [ "$(jq -r '.build // empty' "$metadata_file")" = "$build" ]; then
  echo "BetterTouchTool metadata is already up to date at $version ($build)"
  exit 0
fi

# The appcast carries only Sparkle signatures, no sha256, so hash the release zip itself.
# Hash the folivora.ai URL that package.nix fetches first.
hash="$(
  nix store prefetch-file --json --hash-type sha256 \
    "https://folivora.ai/releases/${file_name}" \
    | jq -r .hash
)"

updated_at="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

jq -n \
  --arg version "$version" \
  --arg build "$build" \
  --arg file_name "$file_name" \
  --arg hash "$hash" \
  --arg minimum_system_version "$minimum_system_version" \
  --arg updated_at "$updated_at" \
  '{
    version: $version,
    build: $build,
    file_name: $file_name,
    hash: $hash,
    minimum_system_version: $minimum_system_version,
    updated_at: $updated_at
  }' > "$metadata_file"

echo "Updated BetterTouchTool to $version ($build)"
echo "hash: $hash"
