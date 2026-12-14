#!/usr/bin/env bash
# Tags the current commit as v<version>-<YYYYMMDD>-<n> and publishes the built
# desktop artifacts in release/ as a GitHub release on origin.
# Build first: vp run dist:desktop:dmg:arm64
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

repo="$(git remote get-url origin | sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##')"
base="$(node -p "require('./apps/desktop/package.json').version")"
prefix="v${base}-$(date +%Y%m%d)"

shopt -s nullglob
assets=(release/T3-Code-"${base}"-*.dmg release/T3-Code-"${base}"-*.zip)
if [ ${#assets[@]} -eq 0 ]; then
  echo "no artifacts for ${base} in release/. run: vp run dist:desktop:dmg:arm64" >&2
  exit 1
fi

git fetch origin --tags --quiet
n=1
while git rev-parse -q --verify "refs/tags/${prefix}-${n}" >/dev/null; do
  n=$((n + 1))
done
tag="${prefix}-${n}"

echo "releasing ${tag} to ${repo} with: ${assets[*]}"
git tag "$tag"
git push origin "$tag"
gh release create "$tag" "${assets[@]}" -R "$repo" --title "$tag" --generate-notes
