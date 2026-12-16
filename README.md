# pr-proof-report

A small script and workflow for GitHub's Pull Request Artifacts preview. `scripts/make-proof.sh` builds a Markdown report bound to a commit SHA, with every status taken from a real exit code: a failed step says `FAILED`, a step that never ran says `not run`, and only a zero exit says `passed`. The workflow publishes it with `gh pr-artifact publish --name dotnet-verification --commit <sha>`.

The report is evidence. Required status checks and branch protection stay the gate.

I did not run the publishing step against GitHub, because the feature is a preview and the workflow was not exercised on a live pull request. What the tests cover is the report script, against real git history: a green change with a migration, a failing test, and a broken build. Run them in Docker:

```bash
docker run --rm -v "$PWD:/src" mcr.microsoft.com/dotnet/sdk:10.0 \
  bash -c "cp -r /src /w && cd /w && bash test/run.sh"
```
