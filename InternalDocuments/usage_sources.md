# Usage numbers: where they come from

The [Build Statuses](../builds/index.md) page shows approximate usage numbers (downloads, users, or both) for each main project.
This explains where each number comes from. Small scripts fetch them all automatically every week, so nobody looks them up by hand.

## Two kinds of numbers

1. **Downloads**: what the package registry reports. This is easy to automate, but it overcounts, because every CI build downloads the package again.
1. **Users**: how many GitHub repositories depend on the project ("Used by" on GitHub's dependents page). This is closer to real users, but it misses private code and it only works where GitHub can parse the build files.

Where we can, show both. Downloads always mean **downloads in the last 30 days, shown in thousands (k)**, so the projects can be compared. Used by is a count of repositories.

For sources that only publish an all-time total:

1. NuGet: weekly totals from [NuGet Trends](https://www.nugettrends.com) (\`/api/package/history/<id>\`); the last four weeks, scaled to 30 days.
1. RubyGems: daily totals from [BestGems](https://bestgems.org) (\`/api/v1/gems/<gem>/total_downloads.json\`); today minus 30 days ago.
1. C++ and C++.Qt release downloads, and VIPM: no history exists anywhere, so the collector stores the total in \`_data/usage.yml\` (\`downloads_total\`) and subtracts the total from the version committed at least 30 days earlier, scaled to 30 days. These first show a number in mid-January 2027.

## Main projects

| Project | Downloads source | Example call | Sample (2026-12-17) | Users source |
|---|---|---|---|---|
| .Net | NuGet search API | `https://azuresearch-usnc.nuget.org/query?q=packageid:ApprovalTests` → `.data[0].totalDownloads` | 12.9M all time; about 175k in the last 30 days (NuGet Trends) | GitHub dependents: 3,456 repos |
| C++ | GitHub release asset downloads (the single header) | `gh api repos/approvals/ApprovalTests.cpp/releases` → sum of `.assets[].download_count` | 37,654 all time | GitHub dependents shows 0, because header-only code isn't detected. Also packaged on vcpkg and Conan Center, but neither publishes download counts. |
| C++.Qt | GitHub release asset downloads | Same as C++ | 108 all time | none |
| Go | No download numbers (the Go module proxy doesn't publish any) | none | none | pkg.go.dev "Known importing modules" (HTML scrape of `?tab=importedby`): 1 |
| Java | Sonatype Publisher Insights (log in at `central.sonatype.com/publishing/insights`), by hand; there is no API | none | 504.1K in November 2026 | GitHub dependents: 2,381 repos (largest package) |
| JavaScript | npm downloads API, for both package names | `https://api.npmjs.org/downloads/point/last-month/@approval-tests/approvals` and `.../approvals` → `.downloads` | 22,928 + 28,575 per month | GitHub dependents: 352 repos |
| LabVIEW | VIPM installs badge (read the number from the SVG) | `https://www.vipm.io/package/sas_lib_approval_tests/badge.svg?metric=installs` | 2,651 installs | none (VIPM stars aren't users) |
| PHP | Packagist stats API | `https://packagist.org/packages/approvals/approval-tests/stats.json` → `.downloads.monthly` / `.total` | 4,422 per month, 324,315 total | GitHub dependents: 1,258 repos |
| Python | pypistats API | `https://pypistats.org/api/packages/approvaltests/recent` → `.data.last_month` | 108,594 per month | GitHub dependents: 630 repos |
| Ruby | RubyGems API | `https://rubygems.org/api/v1/gems/approvals.json` → `.downloads` | 1.99M all time; about 29k in the last 30 days (BestGems) | GitHub dependents: 234 repos |
| Swift | No download numbers (Swift Package Manager doesn't publish any) | none | none | none (GitHub dependents shows 0) |
| Lua | Not found on LuaRocks; needs checking | none | none | none |
| Perl | CPAN publishes no download counts. Also check whether `Test-Approvals` on CPAN is this project. | none | none | none |
| Dart | pub.dev score API | `https://pub.dev/api/packages/approval_tests/score` → `.downloadCount30Days` | 1,234 per month | GitHub dependents: 7 repos |
| Elixir | Not published on Hex (the `hex.pm` API returns 404 for `approval_tests`) | none | none | none |
| Objective C | none (no package) | none | none | none |

Starter projects and koans get no numbers.

## Notes on the GitHub dependents count

There is no API for "Used by". `github_dependents.sh` scrapes `https://github.com/approvals/<repo>/network/dependents` for the `N Repositories` text.
A repo that publishes several packages (Java, JavaScript) has a separate count for each, chosen with `?package_id=`. The script reads every package's count and keeps the largest, because adding them would count the same users more than once.
Repos where GitHub can't detect dependents (C++, Go, Swift, LabVIEW and others) show 0, so the page shows no "Used by" number for them. The page can break whenever GitHub changes its layout; the collector then fails and names the source, and the numbers aren't updated.

## How it works

1. `tools/usage/<source>.sh`: one small script per source, each printing one number: `nuget.sh`, `npm.sh`, `pypi.sh`, `rubygems.sh`, `packagist.sh`, `pubdev.sh`, `vipm.sh`, `github_releases.sh`, `github_dependents.sh`, `goimporters.sh`. They need only `curl`, `jq` and `gh`.
1. `tools/usage/collect_usage.sh` runs them all and writes `_data/usage.yml`. If any source fails, it names the failures, exits non-zero, and leaves the file unchanged.
1. `builds/index.md` shows the numbers in the Downloads and Used by columns through `_includes/usage_number.html`, which shows downloads in thousands (`175k`, `4.4k`) and links each number to its source.
1. `.github/workflows/update_usage.yml` runs the collector every Monday (and on demand) and commits `_data/usage.yml` when it changes. `build_jekyll.yml` deploys when that workflow finishes.

## Java, by hand

Sonatype has no API for download numbers, so Java's monthly number is copied by hand into `_data/usage_manual.yml`, and the collector picks it up from there.
To update it, log in to [Publisher Insights](https://central.sonatype.com/publishing/insights), select the `com.approvaltests` namespace, and copy "Total Downloads" for the last full month into `downloads` and `month`.
Scarf, which Sonatype links to, could make this automatic, but it needs its own enrollment and an API token.

## Decisions

1. JavaScript adds both npm package names together (`approvals` and `@approval-tests/approvals`).
1. Starter projects and koans get no numbers.
1. .Net counts the `ApprovalTests` package only, not related packages such as `ApprovalUtilities`.
1. Downloads are the last 30 days in thousands (k); Used by stays a plain count of repositories, so small counts stay readable.

