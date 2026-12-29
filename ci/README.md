# Publishing pipeline

These files build https://docs.cloudfoundry.org and publish it. Concourse runs them in the [cf-current pipeline](https://bosh.ci.cloudfoundry.org/teams/wg-docs/pipelines/cf-current).

| Job | What it does | Starts |
|---|---|---|
| `oss-bind` | Builds the site with Bookbinder | On a change in this repository or a content repository |
| `oss-staging` | Publishes to https://docs-staging.cloudfoundry.org | After `oss-bind` passes |
| `oss-production` | Publishes the same build to https://docs.cloudfoundry.org | By hand, after checking staging |

The `uaa-api-*` jobs publish the UAA API docs from the `gh-pages` branch of [cloudfoundry/uaa](https://github.com/cloudfoundry/uaa/tree/gh-pages), served by nginx. `uaa-api-staging` starts on a change there; `uaa-api-prod` is started by hand.

Both sites are served through Cloudflare. Their apps tell it to keep pages and redirects for five minutes, so a change can take that long to show after a deploy. A reader's browser can keep a page for longer, depending on a setting in the Cloudflare account.

## Files

- `build-site.sh`: builds the site and packs it with the web app that serves it.
- `build-site.yml`: the Concourse task that runs the script.
- `bookbinder/`: gems for the build. Bookbinder needs Ruby 2.6. `ruby-compat.rb` stops two deprecated Ruby features in those gems from warning, and keeps them working on Ruby versions that removed them.
- `app/`: gems and start file for the web app. They replace the ones Bookbinder generates, which need a Ruby version that `cflinuxfs4` does not have. `googlefb873635f2f14682.html` is the Google Search Console site check file, copied into the site after the build.
- `app-manifest.yml`: Cloud Foundry settings for the web app.
- `uaa-api/`: nginx settings, MIME types and Cloud Foundry settings for the UAA API docs app.
- `pipeline.yml`: the pipeline.

## Build the site on your computer

Clone the repositories in `config.yml` next to this one, then run the command below from the directory that holds them all. Clone the full history: the "Page last updated" dates come from it.

```bash
docker run --rm --platform linux/amd64 -v "$PWD:/work" -w /work \
  cloudfoundry/cfdocs-bookbinder \
  docs-book-cloudfoundry/ci/build-site.sh site
```

The result is `site/final_app.zip`.

## Update the web app's Ruby or gems

1. Choose a Ruby version that the [Ruby buildpack](https://github.com/cloudfoundry/ruby-buildpack/releases) supports, and set the buildpack version in `app-manifest.yml`.
2. Change `app/Gemfile`, then run `bundle lock --update` in `app/` with that Ruby version.
3. Merge, then check the staging site.

## Change the pipeline

Concourse does not read `pipeline.yml` by itself. After a change is merged, a member of the Docs WG approvers team sets it:

```bash
fly -t wg-docs set-pipeline -p cf-current -c ci/pipeline.yml -l secrets.yml
```

`secrets.yml` holds `slack-webhook-url`. Keep it out of the repository. Concourse supplies the other credentials.
