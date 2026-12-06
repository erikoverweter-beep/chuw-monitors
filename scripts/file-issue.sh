#!/usr/bin/env bash
# Opens, updates or closes one labelled issue in the PRIVATE chuw-scan repo.
# Details never go to this public repo's logs: the body is read from a file.
#   file-issue.sh open  <label> <title> <body-file>
#   file-issue.sh close <label> <closing comment>
set -euo pipefail
: "${GH_TOKEN:?CHUW_SCAN_TOKEN secret not set}"
: "${TARGET_REPO:?}"
action="$1" label="$2"
api() { curl -sS --fail-with-body --max-time 15 -o /dev/null -w '%{http_code}\n' \
  -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" "$@" >/dev/null; }
existing="$(curl -sS --fail --max-time 15 -H "Authorization: Bearer $GH_TOKEN" \
  "https://api.github.com/repos/${TARGET_REPO}/issues?state=open&labels=${label}&per_page=1" | jq -r '.[0].number // empty')"
run_url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"
if [ "$action" = "open" ]; then
  title="$3" body_file="$4"
  body="$(cat "$body_file")"$'\n\n'"Run (shows OK or FAIL only): ${run_url}"
  api -X POST "https://api.github.com/repos/${TARGET_REPO}/labels" \
    -d "$(jq -n --arg n "$label" '{name:$n,color:"b60205",description:"Opened by chuw-monitors"}')" || true
  if [ -z "$existing" ]; then
    api -X POST "https://api.github.com/repos/${TARGET_REPO}/issues" \
      -d "$(jq -n --arg t "$title" --arg b "$body" --arg l "$label" '{title:$t,body:$b,labels:[$l]}')"
  else
    api -X POST "https://api.github.com/repos/${TARGET_REPO}/issues/${existing}/comments" \
      -d "$(jq -n --arg b "$body" '{body:$b}')"
  fi
  echo "Filed in the private repo under label ${label}."
elif [ "$action" = "close" ] && [ -n "$existing" ]; then
  api -X POST "https://api.github.com/repos/${TARGET_REPO}/issues/${existing}/comments" \
    -d "$(jq -n --arg b "$3" '{body:$b}')"
  api -X PATCH "https://api.github.com/repos/${TARGET_REPO}/issues/${existing}" -d '{"state":"closed","state_reason":"completed"}'
  echo "Closed the open ${label} issue."
fi
