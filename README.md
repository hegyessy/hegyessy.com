# hegyessy.com

Zev 0.10 renders the résumé, the invitation at `/rsvp` and a Markdown blog.
Tailwind 4 builds the stylesheet. Render hosts the static export.

## Run and test

Install Erlang/OTP 28 or newer and rebar3. The first build needs GitHub SSH
access to the private `hegyessy/zev` repository and downloads the pinned
Tailwind compiler. On macOS with Homebrew's versioned OTP 28, add
`export PATH="$(brew --prefix erlang@28)/bin:$PATH"` to your shell.

```sh
bin/zev server --no-shell    # http://127.0.0.1:8080
bin/zev test
bin/export                  # _build/public
```

Edit `priv/work-history.json`, the Mustache files in `priv/views`, or
`assets/tailwind.css`. Put site icons and other public assets in `priv/public`.
The export includes the current public routes, blog, assets and a custom
`404.html`. Add any new standalone page to both `src/homepage.erl` and
the list in `bin/export`.

## Write a post

Create `priv/content/posts/my-first-post.md` with a URL-safe filename.

```markdown
---
title: My first post
date: "2026-12-29"
description: A sentence for the listing.
draft: true
---
# My first post

Write the article here.
```

Remove `draft: true` to publish at `/blog/my-first-post/`. The home page
links to `/blog` once a post is published. The index lists the newest 100.
Drafts are excluded from the site. **This GitHub repository is public.**
Keep private writing outside Git.

## Publish

Push to `master` to publish. [GitHub Actions](https://github.com/hegyessy/hegyessy.com/actions/workflows/deploy.yml)
runs `bin/publish`, which tests the site, exports it and pushes the generated
files and font installer to `render`. Render deploys that branch automatically.
The `SOURCE_COMMIT` file on `render` identifies the source revision and stays
outside the web root. Check Render's deploy log for the final hosting status.

Only `master` can use the `render-publish` GitHub environment. Its
`ZEV_DEPLOY_KEY` secret matches a read-only deploy key on `hegyessy/zev`.
The workflow uses it for dependency fetching and uses GitHub's built-in
token to push to this repository. The Equity variables stay on Render.

To retry, run **Publish to Render** on `master` in Actions. If the same
revision is already on `render`, retry the deploy in Render instead.
For a local check without publishing, run `bin/zev test` and `bin/export`.

Render Static Site settings

- Branch `render`
- Build command `./render-build`
- Publish directory `public`

The launcher uses an installed `escript` when available. On Render’s Linux
static builder it can download a pinned Erlang/OTP release from Hex, verify
its SHA-256 checksum and unpack it outside `public` for this build only.
`render-build.escript` installs the fonts and updates the stylesheet.

## Equity

Development uses locally installed Equity A with a Georgia fallback.
Keep the WOFF2 originals **outside the checkout**. Render's build adds
the four webfonts to the published site from service environment variables.
Each value is the single-line Base64 encoding of the original WOFF2 file.

| Variable | File |
| --- | --- |
| `EQUITY_REGULAR_BASE64` | `equity_a_regular.woff2` |
| `EQUITY_BOLD_BASE64` | `equity_a_bold.woff2` |
| `EQUITY_ITALIC_BASE64` | `equity_a_italic.woff2` |
| `EQUITY_BOLD_ITALIC_BASE64` | `equity_a_bold_italic.woff2` |

The browser can download the webfonts. Neither Git branch should contain
their bytes or encoded values. Rebuild on Render after replacing a font.
