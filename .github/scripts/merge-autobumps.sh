#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_REPOSITORY:?Repository name is required}"
repo="repos/$GITHUB_REPOSITORY"
bot='github-actions[bot] <41898282+github-actions[bot]@users.noreply.github.com>'
package_change='^M[[:space:]]((Formula|Casks)/([a-z0-9@+_.-]+/)*([a-z0-9@+_.-]+)\.rb)$'

# The checks are PR workflows. A push run or a successful run for an older SHA
# cannot satisfy this gate. Use the latest run, including any pending rerun.
latest_successful_run() {
  gh api --method GET "$repo/actions/workflows/$1/runs" \
    -f event=pull_request -f branch="$branch" -f head_sha="$head" -F per_page=1 \
    --jq '.workflow_runs[0] | select(.status == "completed" and .conclusion == "success") | .id'
}

successful_jobs() {
  # A failed-job rerun can leave successful jobs in an earlier attempt.
  gh api --paginate --slurp "$repo/actions/runs/$1/jobs?filter=all&per_page=100" |
    jq -c --arg head "$head" '[.[].jobs[] | select(.head_sha == $head)] | group_by(.name)
      | map(max_by([.run_attempt, .id]) | select(.conclusion == "success") | .name)'
}

pull_requests=$(gh api --paginate "$repo/pulls?state=open&base=main&per_page=100" --jq '
  .[] | select(.draft == false and .head.repo.full_name == .base.repo.full_name)
  | select(.user.login == .base.repo.owner.login or .user.login == "github-actions[bot]")
  | select(.head.ref | test("^(bump-|concord-proxy-[0-9]|omlx-[0-9]|oppo-connect-[0-9])"))
  | [.number, .head.ref, .head.sha] | @tsv')

while IFS=$'\t' read -r number branch head; do
  [[ -n "$number" ]] || continue
  git fetch --no-tags origin '+refs/heads/main:refs/remotes/origin/main' \
    "+refs/pull/$number/head:refs/autobump/pr-$number"
  [[ $(git rev-parse "refs/autobump/pr-$number") == "$head" ]] || continue
  base=$(git rev-parse refs/remotes/origin/main)
  read -r parent extra_parents <<< "$(git show -s --format=%P "$head")"
  [[ -n "$parent" && -z "$extra_parents" ]] || continue
  [[ $(git show -s --format='%an <%ae>%n%cn <%ce>' "$head") == "$bot"$'\n'"$bot" ]] || continue
  if git show -s --format=%B "$head" | grep -i '^Co-authored-by:' >/dev/null; then
    continue
  fi

  change=$(git diff --name-status --no-renames "$parent" "$head")
  [[ "$change" =~ $package_change ]] || continue
  package_file=${BASH_REMATCH[1]}
  package_token=${BASH_REMATCH[4]}
  case "$branch" in
    bump-"$package_token"-*) ;;
    concord-proxy-[0-9]*) [[ "$package_file" == Formula/concord-proxy.rb ]] || continue ;;
    omlx-[0-9]*) [[ "$package_file" == Casks/omlx.rb ]] || continue ;;
    oppo-connect-[0-9]*) [[ "$package_file" == Casks/oppo-connect.rb ]] || continue ;;
    *) continue ;;
  esac

  test_run=$(latest_successful_run tests.yml)
  lint_run=$(latest_successful_run actionlint.yml)
  [[ -n "$test_run" && -n "$lint_run" ]] || continue

  # A successful workflow can still contain skipped jobs. Require the jobs
  # that perform the existing formula, cask and workflow checks to have run.
  test_jobs=$(successful_jobs "$test_run")
  lint_jobs=$(successful_jobs "$lint_run")
  jq -e 'any(.[]; startswith("test-bot (macos-"))
    and any(.[]; startswith("test-bot (ubuntu-")) and index("casks") != null
  ' <<< "$test_jobs" >/dev/null || continue
  jq -e 'index("workflow-syntax") != null' <<< "$lint_jobs" >/dev/null || continue

  pr=$(gh pr view "$number" --repo "$GITHUB_REPOSITORY" \
    --json state,isDraft,baseRefName,baseRefOid,headRefOid,mergeStateStatus,reviewDecision,autoMergeRequest)
  if ! jq -e --arg head "$head" '
    .state == "OPEN" and (.isDraft | not) and .baseRefName == "main"
    and .headRefOid == $head and .autoMergeRequest == null
    and .reviewDecision != "CHANGES_REQUESTED" and .reviewDecision != "REVIEW_REQUIRED"
  ' <<< "$pr" >/dev/null; then
    continue
  fi

  if [[ "$parent" != "$base" ]]; then
    # Refresh this single-file bump only when main has not changed that file.
    # The new head must pass both PR workflows before it can be merged.
    git merge-base --is-ancestor "$parent" "$base" || continue
    git diff --quiet "$parent" "$base" -- "$package_file" || continue
    git switch --detach "$base"
    git cherry-pick "$head"
    git push --force-with-lease="refs/heads/$branch:$head" origin "HEAD:refs/heads/$branch"
    echo "Updated #$number to current main for another round of PR checks."
    continue
  fi

  if ! jq -e --arg base "$base" '
    .baseRefOid == $base and .mergeStateStatus == "CLEAN"
  ' <<< "$pr" >/dev/null; then
    continue
  fi
  git push origin "$head:refs/heads/main"
  echo "Fast-forwarded main to $head from #$number."
done <<< "$pull_requests"
