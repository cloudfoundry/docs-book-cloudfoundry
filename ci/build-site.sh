#!/usr/bin/env bash
# Build the documentation site and write OUTPUT_DIR/final_app.zip.
#
# usage: ci/build-site.sh OUTPUT_DIR
#
# The content repositories listed in config.yml must sit next to this one,
# each under its own name. Run it in the image named in ci/build-site.yml.
set -euo pipefail

book=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${1:?usage: ci/build-site.sh OUTPUT_DIR}"
output=$(cd "$1" && pwd)

export BUNDLE_GEMFILE="$book/ci/bookbinder/Gemfile"
export BUNDLE_FROZEN=true
export BUNDLE_PATH="${BUNDLE_PATH:-/tmp/bookbinder-gems}"
export BUNDLE_APP_CONFIG=/tmp/bookbinder-bundle-config

cd "$book"

# Dates for the home page. Bookbinder dates other pages from their content
# repository's history but finds none for the book's own index page.
SITE_PUBLISHED=$(date +%s)
INDEX_LAST_MODIFIED=$(git -c safe.directory="$book" log -1 --format=%at \
  --invert-grep --fixed-strings --grep='[exclude]' \
  -- master_middleman/source/index.html.md.erb)
export SITE_PUBLISHED INDEX_LAST_MODIFIED

bundle install --jobs 4
# ruby-compat.rb removes two Ruby 2.6 deprecations in the gems Bookbinder pins.
RUBYOPT="-r$book/ci/bookbinder/ruby-compat.rb ${RUBYOPT:-}" \
  bundle exec bookbinder bind local --require-valid-subnav-links

# Bookbinder generates an app for Ruby 2.6, which cflinuxfs4 does not have.
# Replace its gem list with one for a supported Ruby.
cp ci/app/Gemfile ci/app/Gemfile.lock ci/app/config.ru final_app/

# Google Search Console's site check file. Added after the bind so that the
# link checker does not report it as a page that nothing links to.
cp ci/app/googlefb873635f2f14682.html final_app/public/

cd final_app
rm -f "$output/final_app.zip"
zip -qr "$output/final_app.zip" \
  Gemfile Gemfile.lock config.ru lib public rack_app.rb redirects.rb \
  search-results.html.erb search.yml
