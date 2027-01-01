#!/usr/bin/env bash
#
# Puts a copy of the website on the branch that GitHub Pages serves from.
#
#   publish.sh live      the site itself, at the top of that branch
#   publish.sh draft     a draft's preview, in a folder of its own
#   publish.sh remove    take a draft's preview away
#
# The published branch ends up looking like this:
#
#   index.html, about.html, ...          the live site
#   _drafts/holiday-hours/index.html     sends a visitor on to the newest version
#   _drafts/holiday-hours/1a2b3c4d/      the newest version of that draft
#
# Each version of a draft gets a new folder, and so a new address. Browsers
# keep GitHub Pages' files for ten minutes without asking again; at the same
# address, someone who had just looked would go on seeing the old colours.
#
# What it is told, all through the environment:
#
#   PAGES_REMOTE   where to push: the repository's address
#   PAGES_BRANCH   the branch GitHub Pages serves from (gh-pages)
#   SOURCE         the folder that holds the website (site)
#   VERSION        the change being published: a commit's full id
#   SITE_PATH      what follows the host in the site's address: "/" or "/my-site/"
#   DRAFT_HOME     for a draft, its folder: _drafts/<name>
#   GH_TOKEN       on GitHub, what lets this push
#
# It never forces a push. If someone else published at the same moment, it
# starts again from what they left.

set -euo pipefail

fail() { echo "::error::$*" >&2; exit 1; }

mode="${1:-}"
case "$mode" in live | draft | remove) ;; *) fail "say what to do: live, draft or remove" ;; esac

: "${PAGES_REMOTE:?PAGES_REMOTE is not set}"
PAGES_BRANCH="${PAGES_BRANCH:-gh-pages}"
SOURCE="${SOURCE:-site}"
SITE_PATH="${SITE_PATH:-/}"
DRAFTS=_drafts

# Only letters, digits and dashes ever become a folder that is later removed.
if [ "$mode" != live ]; then
  [[ "${DRAFT_HOME:-}" =~ ^${DRAFTS}/[a-z0-9][a-z0-9-]{0,80}$ ]] || fail "\"${DRAFT_HOME:-}\" is not a draft's folder"
fi

if [ "$mode" != remove ]; then
  [[ "${VERSION:-}" =~ ^[0-9a-f]{40,64}$ ]] || fail "VERSION should be a commit's full id"
  [[ "$SITE_PATH" =~ ^/([A-Za-z0-9._~-]+/)*$ ]] || fail "SITE_PATH should look like / or /my-site/"
  [ -f "$SOURCE/index.html" ] || fail "there is no $SOURCE/index.html, so there is no home page to publish"
  [ ! -e "$SOURCE/$DRAFTS" ] || fail "$SOURCE/$DRAFTS can't be published: that name is where the drafts' previews go"
  SOURCE=$(cd "$SOURCE" && pwd)
  short="${VERSION:0:8}"
fi

temp="${RUNNER_TEMP:-${TMPDIR:-/tmp}}"
work=$(mktemp -d "${temp%/}/publish.XXXXXX")
trap 'rm -rf "$work"' EXIT
pages="$work/pages"

# A copy of what is published now, or an empty start the very first time.
start() {
  rm -rf "$pages"
  git init --quiet "$pages"
  cd "$pages"
  git remote add origin "$PAGES_REMOTE"
  git config user.name "${PUBLISH_NAME:-github-actions[bot]}"
  git config user.email "${PUBLISH_EMAIL:-41898282+github-actions[bot]@users.noreply.github.com}"
  if [ -n "${GH_TOKEN:-}" ]; then
    # The token is read from the environment each time; it is never written down.
    git config credential.helper '!f() { echo username=x-access-token; echo "password=$GH_TOKEN"; }; f'
  fi

  local found=0
  git ls-remote --exit-code --heads origin "$PAGES_BRANCH" > /dev/null || found=$?
  if [ "$found" = 0 ]; then
    git fetch --quiet --depth 1 origin "$PAGES_BRANCH"
    git checkout --quiet -B published FETCH_HEAD
  elif [ "$found" = 2 ]; then
    if [ "$mode" = remove ]; then
      echo "Nothing has been published yet, so there is no preview to remove."
      exit 0
    fi
    git checkout --quiet --orphan published
  else
    fail "couldn't reach $PAGES_REMOTE"
  fi
}

# Add one line just inside a page's <head>.
into_head() {
  local line="$1"
  shift
  LINE="$line" perl -0777 -pi -e 's{(<head[^>]*>)}{$1\n  $ENV{LINE}}i' "$@"
}

change() {
  local dest base
  case "$mode" in
    live)
      # Everything goes except what only lives here: the previews, the site's
      # own domain if it has one, and the note that tells GitHub Pages to
      # serve the files exactly as they are.
      find . -mindepth 1 -maxdepth 1 \
        ! -name .git ! -name "$DRAFTS" ! -name CNAME ! -name .nojekyll \
        -exec rm -rf -- {} +
      cp -R "$SOURCE/." .
      dest=.
      base="$SITE_PATH"
      message="Publish the live site ($short)"
      ;;
    draft)
      rm -rf -- "$DRAFT_HOME"
      dest="$DRAFT_HOME/$short"
      mkdir -p "$dest"
      cp -R "$SOURCE/." "$dest/"
      base="$SITE_PATH$dest/"
      message="Publish the preview of ${DRAFT_HOME#"$DRAFTS"/} ($short)"

      # A preview is for the people working on it, not for search engines.
      local page
      while IFS= read -r -d '' page; do
        grep -qiE '<meta[^>]+name=.?robots' "$page" || into_head '<meta name="robots" content="noindex">' "$page"
      done < <(find "$dest" -name '*.html' -print0)

      # The draft's own address stays the same and sends people on.
      cat > "$DRAFT_HOME/index.html" <<HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="robots" content="noindex">
  <meta http-equiv="refresh" content="0; url=./$short/">
  <title>Draft preview</title>
</head>
<body>
  <p><a href="./$short/">See the newest version of this draft</a></p>
</body>
</html>
HTML
      ;;
    remove)
      rm -rf -- "$DRAFT_HOME"
      # Don't leave an empty folder's worth of nothing behind.
      rmdir "$DRAFTS" 2> /dev/null || true
      message="Remove the preview of ${DRAFT_HOME#"$DRAFTS"/}"
      ;;
  esac

  # Without this, GitHub Pages leaves out any folder whose name starts with "_".
  touch .nojekyll

  if [ "$mode" != remove ]; then
    # How the workflow knows the address has caught up with this change.
    printf '%s\n' "$VERSION" > "$dest/published-version.txt"

    # The "page not found" page is shown for any wrong address, however deep,
    # so it has to be told where the site starts for its links to work.
    if [ -f "$dest/404.html" ] && ! grep -qiE '<base[ >]' "$dest/404.html"; then
      into_head "<base href=\"$base\">" "$dest/404.html"
    fi
  fi
}

tries=8
for attempt in $(seq 1 $tries); do
  start
  change
  git add --all
  if git diff --cached --quiet; then
    echo "This is already what's published. Nothing to do."
    exit 0
  fi
  git commit --quiet -m "$message"
  if git push --quiet origin "HEAD:refs/heads/$PAGES_BRANCH"; then
    echo "$message"
    exit 0
  fi
  echo "Something else was published at the same moment. Starting again from it (try $attempt of $tries)."
  # A different wait each time, so two that collided don't collide again.
  sleep $((RANDOM % (attempt * 3) + 1))
done

fail "couldn't publish after $tries tries"
