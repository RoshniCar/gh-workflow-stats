# gh-workflow-stats

Check your GitHub Actions workflow run times and success rates from the terminal. Minimal, focused, useful.

## Installation

```bash
gem install gh-workflow-stats
```

## Setup

You need a GitHub token with `repo` scope (or `public_repo` for public repos only):

```bash
export GITHUB_TOKEN=ghp_xxxxxxxxxxxx
```

## Usage

```bash
# Check workflow stats for a repo
gh-workflow-stats rails/rails

# Output:
# 📊 Workflow Stats (last 7 days)
#
# Total runs: 142
# Success rate: 87.3%
# Avg duration: 12m 34s
#
# ✓ 124 passed  ✗ 15 failed  ○ 3 cancelled
#
# By workflow:
#   CI
#     91.2% success (89 runs, avg 8m 12s)
#   Lint
#     100% success (32 runs, avg 2m 45s)
#   Deploy
#     71.4% success (21 runs, avg 4m 18s)
```

### Options

```bash
gh-workflow-stats --help

Options:
  -d, --days DAYS      Number of days to analyze (default: 7)
  -w, --workflow NAME  Filter to specific workflow
  --no-color           Disable colored output
  -v, --version        Show version
  -h, --help           Show this help
```

### Examples

```bash
# Last 30 days
gh-workflow-stats myorg/myapp --days 30

# Filter to CI workflow only
gh-workflow-stats myorg/myapp --workflow ci

# Pipe to other tools
gh-workflow-stats myorg/myapp --no-color | grep "success"
```

## Features

- 📊 Success rate and run counts
- ⏱️ Average, min, max durations
- 🎨 Colored terminal output
- 🔍 Filter by workflow name
- 📅 Configurable time range
- 🚀 Zero dependencies (stdlib only)

## License

MIT
