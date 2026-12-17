# approvals.github.io

The source of https://approvaltests.com, a Jekyll site about Approval Tests.

- `index.md` and `<section>/index.md` (`builds`, `faq`, `howtotest`, `legacycode`, `platforms`, `resources`, `videos`) — page content
- `_layouts/`, `_includes/`, `_sass/`, `css/` — templates and styling
- `images/` — images, with the language logos in `images/languages/`
- `_config.yml` — site settings; `Gemfile` — gems for building locally
- `_site/` — generated output, not in git
- CI: `.github/workflows/build_jekyll.yml` — every push to `master` builds and deploys the live site
