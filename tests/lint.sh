#!/usr/bin/env bash
# Lint the repository: shellcheck over shell sources and over every rendered
# template (run tests/render.py first), shfmt over non-template shell sources,
# actionlint and zizmor over the workflows, ansible-lint over ansible/.
# `--fix` rewrites files with shfmt instead.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

shfmt_opts=(-i 2 -ci)

# Shell sources that are not chezmoi templates (templates are checked rendered).
sources() {
  printf '%s\n' install
  find scripts -maxdepth 1 -type f
  find tests -type f -name '*.sh'
  find home -type f ! -name '*.tmpl' \( -name 'run_*' -o -path '*/dot_local/bin/*' \)
}
mapfile -t files < <(sources | sort -u)

if [[ ${1:-} == --fix ]]; then
  shfmt "${shfmt_opts[@]}" -w "${files[@]}"
  exit 0
fi

status=0
run() {
  echo "==> $1"
  "$@" || status=1
}

run shfmt "${shfmt_opts[@]}" -d "${files[@]}"
run shellcheck "${files[@]}" tests/bats/*.bats

rendered=()
for list in .cache/tests/*/shell-files.txt; do
  [[ -f $list ]] || {
    echo "no rendered output; run tests/render.py" >&2; exit 1
  }
  dir=${list%/shell-files.txt}
  while IFS= read -r f; do rendered+=("$dir/$f"); done <"$list"
done
run shellcheck "${rendered[@]}"

run actionlint
run zizmor --offline .github/workflows
echo "==> ansible-lint"
(cd ansible && PYTHONWARNINGS=ignore ANSIBLE_DEPRECATION_WARNINGS=false ansible-lint 2>&1 |
  grep -v CryptographyDeprecationWarning) || status=1

exit "$status"
