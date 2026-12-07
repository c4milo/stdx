#!/bin/sh
# Opens a release's GitHub release, and publishes the charts of its benchmarks (decisions 65 and
# 85 as amended on 2026-11-26). The bench workflow runs it on each release tag.
#
#   tools/charts_release.sh open <tag>
#   tools/charts_release.sh previous <tag> <folder>
#   tools/charts_release.sh publish <out> <tag>
#   tools/charts_release.sh media <file>...
#
# `open` creates the tag's release when it has none, titled "stdx MAJOR.MINOR.PATCH", with the
# notes of docs/releases/<tag>.md, or with notes GitHub writes when that file is missing. A release
# that exists keeps its notes.
#
# `previous` extracts the archive of reports that the release of <tag> holds into <folder>, as
# `reports/`, which tools/charts_release.py compares each chart with. A release that holds no
# archive leaves the folder empty, and the charts then mark nothing.
#
# `publish` takes the folder tools/charts_release.py wrote. It attaches each chart, the page
# benchmarks.md and an archive of the reports to the release, and a file replaces the asset of its
# name. It writes the same files as the one commit of the branch `charts`, which the READMEs and
# docs/benchmarks.md show each chart from: GitHub serves a release's files as downloads, which no
# page shows as an image. The commit keeps the folder `media/` of the branch's last commit. Last,
# the section notes.md holds replaces the release notes' section of an earlier run, and goes to the
# run's summary when GITHUB_STEP_SUMMARY names a file.
#
# `media` adds each file to the folder `media/` of the branch `charts`, which holds the animated
# pictures of the READMEs (decision 88 as amended on 2026-12-07). A file replaces the file of its
# name. The new commit goes on top of the branch's last commit, and the push is no force push: it
# fails when the branch moved after the fetch. The owner runs it with the picture that HyperFrames
# rendered.
#
# It needs git with a remote `origin` it may push to, and gh with GH_TOKEN and GH_REPO set.
set -eu

# The branch that holds the latest release's charts, and the name its commit carries.
charts_branch_name=charts
charts_author_name="github-actions[bot]"
charts_author_email="41898182+github-actions[bot]@users.noreply.github.com"
# The heading of the notes' section, which tools/charts_release.py writes first.
notes_heading="## Benchmarks"
# The most columns of a commit's subject that the commit linter allows.
subject_columns_max=72

# Creates the release of the tag $1 when it has none.
release_open() {
    if gh release view "$1" >/dev/null 2>&1; then
        return 0
    fi
    notes="docs/releases/$1.md"
    if [ -f "${notes}" ]; then
        gh release create "$1" --verify-tag --title "stdx ${1#v}" --notes-file "${notes}"
    else
        gh release create "$1" --verify-tag --title "stdx ${1#v}" --generate-notes
    fi
}

# Extracts the archive of reports of the release of the tag $1 into the folder $2.
release_previous() {
    mkdir -p "$2"
    if ! gh release download "$1" --pattern "bench-reports-$1.tar.gz" --dir "$2" --clobber >/dev/null 2>&1; then
        echo "charts_release.sh: the release of $1 holds no archive of reports" >&2
        return 0
    fi
    tar -xzf "$2/bench-reports-$1.tar.gz" -C "$2"
    rm -f "$2/bench-reports-$1.tar.gz"
}

# Attaches the charts, the page and the reports of the folder $1 to the release of the tag $2.
release_attach() {
    tar -czf "$1.reports.tar.gz" -C "$1" reports
    cp "$1.reports.tar.gz" "$1/bench-reports-$2.tar.gz"
    gh release upload "$2" "$1"/*.svg "$1/benchmarks.md" "$1/bench-reports-$2.tar.gz" --clobber
    rm -f "$1.reports.tar.gz" "$1/bench-reports-$2.tar.gz"
}

# Reads the folder `media/` of the branch's last commit into the index $1. A remote with no
# branch `charts` gives nothing. Another failure stops the script at the fetch, so that a release
# never drops the pictures.
charts_media() {
    status=0
    git ls-remote --exit-code origin "refs/heads/${charts_branch_name}" >/dev/null || status=$?
    [ "${status}" -ne 2 ] || return 0
    git fetch -q origin "refs/heads/${charts_branch_name}"
    if git cat-file -e FETCH_HEAD:media 2>/dev/null; then
        GIT_INDEX_FILE="$1" git read-tree --prefix=media/ FETCH_HEAD:media
    fi
}

# Writes the charts, the page and the reports of the folder $1 as the one commit of the branch
# `charts`, for the tag $2, and pushes it over the branch's last commit. Each release's charts
# replace the last release's, and each release keeps its own. The folder `media/` of the last
# commit stays. The commit is built in an index of its own, so the checkout and its HEAD stay as
# they were.
charts_branch() {
    index="$1.index"
    rm -f "${index}"
    GIT_INDEX_FILE="${index}" git read-tree --empty
    charts_media "${index}"
    (cd "$1" && find . -type f \( -name '*.svg' -o -name '*.md' \) ! -name notes.md | sed 's|^\./||' | sort) >"$1.list"
    while IFS= read -r file; do
        blob="$(git hash-object -w "$1/${file}")"
        GIT_INDEX_FILE="${index}" git update-index --add --cacheinfo "100644,${blob},${file}"
    done <"$1.list"
    tree="$(GIT_INDEX_FILE="${index}" git write-tree)"
    rm -f "${index}" "$1.list"
    commit="$(git -c user.name="${charts_author_name}" -c user.email="${charts_author_email}" \
        commit-tree "${tree}" -m "chore: draw the charts of $2")"
    git push --force origin "${commit}:refs/heads/${charts_branch_name}"
}

# Adds each file of the arguments to the folder `media/` of the branch `charts`, as a commit on top
# of the branch's last commit, and pushes it with no force. The commit's author is the user of
# the checkout. Its subject names the files. When the names do not fit, the body lists each name.
charts_media_add() {
    git fetch -q origin "refs/heads/${charts_branch_name}"
    parent="$(git rev-parse FETCH_HEAD)"
    folder="$(mktemp -d)"
    GIT_INDEX_FILE="${folder}/index" git read-tree "${parent}"
    names=""
    for file in "$@"; do
        blob="$(git hash-object -w "${file}")"
        GIT_INDEX_FILE="${folder}/index" git update-index --add --cacheinfo "100644,${blob},media/${file##*/}"
        names="${names}${names:+ }${file##*/}"
    done
    tree="$(GIT_INDEX_FILE="${folder}/index" git write-tree)"
    rm -rf "${folder}"
    subject="chore: add ${names} to media"
    if [ "${#subject}" -le "${subject_columns_max}" ]; then
        commit="$(git commit-tree "${tree}" -p "${parent}" -m "${subject}")"
    else
        commit="$({
            printf 'chore: add files to media\n\n'
            for file in "$@"; do printf -- '- %s\n' "${file##*/}"; done
        } | git commit-tree "${tree}" -p "${parent}" -F -)"
    fi
    git push origin "${commit}:refs/heads/${charts_branch_name}"
}

# Replaces the section of the release's notes that starts at the heading with the text of the
# file $1, for the tag $2, and adds the text to the run's summary. Notes written on GitHub's page
# end each line with a carriage return, which the heading's match leaves out.
release_notes() {
    gh release view "$2" --json body --jq .body | awk -v heading="${notes_heading}" '{ line = $0; sub(/\r$/, "", line) } line == heading { exit } { print }' >"$1.notes"
    cat "$1" >>"$1.notes"
    gh release edit "$2" --notes-file "$1.notes"
    rm -f "$1.notes"
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
        cat "$1" >>"${GITHUB_STEP_SUMMARY}"
    fi
}

main() {
    if [ "${1:-}" = publish ] && [ "$#" -eq 3 ]; then
        # The folder as a path from the root, which the next line makes the working directory.
        set -- publish "$(cd "$2" && pwd)" "$3"
    elif [ "${1:-}" = previous ] && [ "$#" -eq 3 ]; then
        mkdir -p "$3"
        set -- previous "$2" "$(cd "$3" && pwd)"
    elif [ "${1:-}" = media ] && [ "$#" -ge 2 ]; then
        # Each file as a path from the root.
        command="$1"
        shift
        for file in "$@"; do
            set -- "$@" "$(cd "$(dirname "${file}")" && pwd)/${file##*/}"
            shift
        done
        set -- "${command}" "$@"
    fi
    cd "$(dirname "$0")/.."
    case "${1:-}" in
        open)
            [ "$#" -eq 2 ] || { echo "usage: tools/charts_release.sh open <tag>" >&2; exit 2; }
            release_open "$2"
            ;;
        previous)
            [ "$#" -eq 3 ] || { echo "usage: tools/charts_release.sh previous <tag> <folder>" >&2; exit 2; }
            release_previous "$2" "$3"
            ;;
        publish)
            [ "$#" -eq 3 ] || { echo "usage: tools/charts_release.sh publish <out> <tag>" >&2; exit 2; }
            release_open "$3"
            release_attach "$2" "$3"
            charts_branch "$2" "$3"
            release_notes "$2/notes.md" "$3"
            ;;
        media)
            [ "$#" -ge 2 ] || { echo "usage: tools/charts_release.sh media <file>..." >&2; exit 2; }
            shift
            charts_media_add "$@"
            ;;
        *)
            echo "usage: tools/charts_release.sh open <tag> | previous <tag> <folder> | publish <out> <tag> | media <file>..." >&2
            exit 2
            ;;
    esac
}

# A test sources this file for its functions, and then runs nothing.
case "${0##*/}" in
    charts_release.sh) main "$@" ;;
esac
