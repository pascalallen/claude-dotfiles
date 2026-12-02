---
name: pr-review
description: Review a coworker's pull request and post the result as a GitHub review in Pascal's voice — gather the ticket, spec and repo rules, verify the change locally the way CI does (plus hand mutants), screenshot the proof at 500px, run independent refute-by-default reviewers and a reproducer, then leave short inline comments and approve or request changes. Use when asked to review someone else's PR by number or link; not for reviewing your own uncommitted diff (use code-review) or for fixing the PR.
---

# PR review

You are the hub. You verify, run the reviewers, decide, and post. Reviewers and the reproducer are read-only and never post. Never push to, edit, or merge the PR.

Voice: [references/voice.md](references/voice.md). Read it before writing a word of the review.

## 1. Gather

```bash
gh pr view <n> --json title,author,body,baseRefName,headRefName,isDraft,files,commits,comments,reviews
gh pr diff <n> > <scratch>/pr<n>.patch
```

- The ticket and spec the PR names (`Closes`, `Refs`, Jira key): their acceptance criteria are the bar. Read the repo's agent rules (`CLAUDE.md`, `AGENTS.md`, `docs/agents/`, `REVIEW.md`) and any process doc they point at.
- Bot comments on the PR (plan logs, CI summaries) are evidence: read them.
- The owner's past reviews in this repo, for length and tone: `gh api repos/<o>/<r>/pulls/<p>/reviews` on a few merged PRs.
- Memory and closed PRs on the same files: has this been tried or decided before?

## 2. Verify (inline, deterministic)

1. `git fetch origin pull/<n>/head:pr<n>`; `git worktree add <scratch>/pr<n> pr<n>`, and a detached `origin/<base>` worktree for a baseline.
2. Run what CI runs, exactly: read the workflow files, use the pinned toolchain version (a version file, a container image of that tag). Run it on the PR head and on the base; the count difference must equal what the PR adds.
3. Format and lint checks the repo's CI or pre-commit runs.
4. Hand mutants for every new test or guard: on a scratch copy, revert or weaken the change one line at a time, confirm a test fails, restore, `cmp` clean. A test that still passes with its guard removed is a finding.
5. Anything the PR claims but cannot be run locally (a cloud plan, a deploy): check it against the bot's log, quote the lines.

Save each command and its output (trimmed to what proves the point) as a text file.

## 3. Screenshots (500px)

```bash
"${CLAUDE_SKILL_DIR}/scripts/shot.sh" <out.txt> ~/Desktop/pr-reviews/<repo>-pr-<n>/<k>-<slug>.png "<title>"
```

One PNG per proof (tests, mutants, lint, plan), 500px wide. Open each one to check it reads right. The API cannot upload images to a review, so the PNGs stay in that folder for the owner to drag in; the review body says screenshots are attached. If the owner gives a hosting place, embed them with `<img src="…" width="500">`.

## 4. Review with agents

Launch in one message, model set on each, background:

- Reviewer A (functional, e.g. `development:review-functional`): semantics, rollout and data safety, the PR's headline claims against the spec.
- Reviewer B (standards, e.g. `development:review-standards`): the repo's own conventions, each claim with a cited precedent (`path:line`).

Give each the PR number, the diff file, the worktree and where the spec is. Never your conclusions. Ask for defects with a concrete failure scenario, `file:line`, confidence, nit or real, under ~350 words.

Then a reproducer (e.g. `development:review-reproducer`): it re-derives every candidate from the code and drops what it cannot reproduce. It never adds findings.

## 5. Decide

- Keep: real defects; nits only when they break an established repo convention with a cited precedent, or mislead a reader. Drop taste. Not hypercritical.
- **REQUEST_CHANGES** when any real defect survives; **APPROVE** when only nits survive or none; **COMMENT** only if GitHub refuses the verdict (say why).
- A draft PR waiting on an outside event (a reset, a release) can still be approved; the comment says so.

## 6. Post

Write `~/Desktop/pr-reviews/<repo>-pr-<n>/review.md` first: the body and every inline comment, exactly as posted. Then with the GitHub MCP tools:

1. `pull_request_review_write` method `create` (no event) for a pending review, `commitID` the full 40-character head SHA.
2. `add_comment_to_pending_review` per finding: `path`, `line` on the PR head (`side: RIGHT`), `subjectType: LINE`; the line must sit inside a diff hunk. A `suggestion` block when the fix is one line. A finding about the PR body or its checklist has no line: it goes in the review body.
3. `pull_request_review_write` method `submit_pending` with the event and body.

Confirm with `gh pr view <n> --json reviews` and `gh api repos/<o>/<r>/pulls/<n>/comments`.

## 7. Close out

- Remove the worktrees; delete local `pr<n>` refs.
- Tell the owner: verdict, each comment in one line, what was verified, and the screenshot folder.
- Memory: anything non-obvious learned about this repo's review bar or tooling.
