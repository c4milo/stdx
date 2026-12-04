# shellcheck shell=bash
#
# stdx's version at a checkout, for a report's table of fields, which each chart names under its
# title (decision 85 as amended on 2026-12-04). It is the release tag at the commit, or the latest
# tag before it and the count of commits after that tag, as `v0.6.0+4`. A checkout with no tag in
# its history names `unknown`, and tools/charts.py then takes the release it draws.
#
# bench/run.sh sources this file. tools/charts_release_test.py runs it.

# Prints the version of the checkout at $1.
stdx_version() {
  local described
  if ! described="$(git -C "$1" describe --tags --match 'v[0-9]*' 2>/dev/null)"; then
    echo unknown
    return
  fi
  if [[ "$described" =~ ^(.*)-([0-9]+)-g[0-9a-f]+$ ]]; then
    described="${BASH_REMATCH[1]}+${BASH_REMATCH[2]}"
  fi
  echo "$described"
}
