#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
branch="${1:-bestgsi-cleanup}"

if ! git remote get-url upstream >/dev/null 2>&1; then
    echo "No upstream remote. Add https://github.com/SimonSchubert/omalauncher as upstream." >&2
    exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
    echo "Working tree is not clean. Commit or stash changes before syncing." >&2
    exit 1
fi

if [ "$branch" = "main" ]; then
    echo "Refusing to merge upstream into main; use the fork branch." >&2
    exit 1
fi

if ! git show-ref --verify --quiet "refs/heads/$branch"; then
    echo "Branch $branch does not exist." >&2
    exit 1
fi

if [ "$(git branch --show-current)" != "$branch" ]; then
    git switch "$branch"
fi

git fetch upstream --prune
if git show-ref --verify --quiet refs/heads/main; then
    git branch -f main upstream/main
fi

if ! git merge --no-edit upstream/main; then
    echo "Merge conflicts while merging upstream/main. Resolve them, commit, then rerun this script." >&2
    exit 1
fi

old_dirs="$(find app/src owl/src -type d -path '*/dev/omalauncher' -print)"
old_refs="$(git grep -n -E 'dev\.omalauncher|dev/omalauncher|dev_omalauncher|Java_dev_omalauncher_' -- \
    app/src owl/src app/build.gradle.kts settings.gradle.kts fastlane/Appfile app/play-permissions.txt \
    ':!app/src/main/kotlin/dev/bestgsi/launcher/ui/store/ShareWidgetScreen.kt' || true)"
if [ -n "$old_dirs" ] || [ -n "$old_refs" ]; then
    echo "Upstream merge left old package references; migrate them to dev.bestgsi.launcher before building." >&2
    if [ -n "$old_dirs" ]; then printf '%s\n' "$old_dirs" >&2; fi
    if [ -n "$old_refs" ]; then printf '%s\n' "$old_refs" >&2; fi
    exit 1
fi

export JAVA_HOME="${JAVA_HOME:-/home/jre/jdk17}"
export ANDROID_HOME="${ANDROID_HOME:-/home/jre/Android/Sdk}"

if [ ! -f app/libs/sherpa-onnx.aar ]; then
    ./scripts/fetch-sherpa.sh
fi
if [ ! -f app/src/main/jniLibs/arm64-v8a/libproot.so ]; then
    ./scripts/fetch-proot.sh
fi
if [ ! -f app/src/main/cpp/ghostty-vt/host/libghostty-vt.a ] || [ ! -f app/src/main/cpp/ghostty-vt/arm64-v8a/libghostty-vt.a ]; then
    ./scripts/fetch-ghostty-vt.sh
fi

./gradlew :owl:test :app:testFossDebugUnitTest :owl:owlJar :app:assembleFossDebug :app:lintFossDebug :app:lintPlayDebug
./scripts/sanitize-c.sh

git log -1 --oneline
