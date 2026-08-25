# PRD policy

Every feature and every hotfix gets a PRD, approved before the PR is reviewed.

Agreed by Rahul and Koushik, August 2026. This document is the rule; the CI gate
is the enforcement.

---

## The rule

1. **Write the PRD first.** Open an issue with the **PRD (full)** or **PRD (lite)**
   template. It lands with the `PRD` and `prd:draft` labels.
2. **Get comments.** Post it in the team channel. Everyone reviews the approach,
   not the code, because there is no code yet.
3. **Get approval.** Sapna signs off on architecture and codebase fit. The approver
   removes `prd:draft` and adds `prd-approved`.
4. **Then raise the PR.** Link the PRD in the PR description: `PRD: #1234`.
5. **CI checks it.** A PR whose PRD is missing or unapproved cannot merge.

We are not reviewing PRs without an approved PRD. That is the whole point: an audit
trail of what we built and why, written while the decision was still open.

## Which template

| Situation                                                       | Template   |
| --------------------------------------------------------------- | ---------- |
| Crosses a repo boundary                                           | full       |
| Changes an API, storage, or embed contract                        | full       |
| Needs a migration or a flag                                       | full       |
| A reviewer could reasonably disagree about the approach           | full       |
| Small self-contained feature in one repo                          | lite       |
| Bug fix                                                           | lite       |
| Hotfix — **the PRD is the RCA**                                   | lite       |
| Dependency bump, revert, generated file, typo                     | none: use `prd-exempt` |

If a full PRD gets too long to read in one sitting, that is a signal to cut scope,
not to split it into linked documents.

## The section that matters

**What are we explicitly NOT doing.**

It is the section reviewers should read first and the one most often left empty.
Mark each item **cut** or **deferred**, and mean it. Anything revived later needs
its own PRD. A PRD without this section is not approved, no matter how good the
rest is.

## Escape hatch

A maintainer may add `prd-exempt` to a PR to skip the gate. Say why in the PR
description. Anyone with write access can apply it, and every use is visible in
the PR timeline. It exists so the gate never blocks a real outage fix — use it for
that, then write the RCA as a lite PRD afterwards.

## Where PRDs live

**In a GitHub issue, in the repo the work lands in.** Not Google Docs, not a Slack
thread, not a loose `.md` on a branch. Those all still exist from before this
policy and are fine as links, but a new PRD is an issue, so the gate can read it
and so the audit trail sits next to the code.

Cross-repo work: open the PRD in the repo where most of the change lands and link
it from the others as `databrainhq/backend#3379`.

## Labels

| Label          | Meaning                                                        |
| -------------- | -------------------------------------------------------------- |
| `PRD`          | This issue is a PRD.                                            |
| `prd:draft`    | Being written. Not ready for review.                            |
| `prd:lite`     | One-pager.                                                      |
| `prd-approved` | Approved. PRs referencing it may merge.                         |
| `prd-exempt`   | On a **PR**, not an issue. Skips the gate.                      |

Only `prd-approved` is load-bearing for CI. The others are for humans.

## Setup

See [`setup/install-prd-gate.sh`](../setup/install-prd-gate.sh). Three steps cannot
be scripted safely and need an org admin:

1. `databrainhq/.github` → Settings → Actions → General → Access → allow org repos.
2. Add the org secret `PRD_GATE_TOKEN` (read access to Issues) for cross-repo links.
3. Make `PRD gate / prd` a required status check on each repo's default branch.

Until step 3 is done the gate reports but does not block.

## Writing a PRD with Edith

`/edith-prd <github issue url>` drafts a PRD into an existing issue: it reads the
repo, reads the three most recently approved PRDs as style examples, and posts a
draft as a comment for you to edit.

Edith never approves a PRD and never applies `prd-approved`. A person does that.

Once approved, `/edith-build <issue url>` hands the PRD to a Cursor cloud agent,
which branches, implements, and opens a PR that links back to the PRD.
