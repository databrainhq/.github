# PRD: <name>

|          |                                                      |
| -------- | ---------------------------------------------------- |
| Status   | draft \| ready-for-review \| ready-for-impl \| shipped |
| Owner    | <name>                                               |
| Date     | <YYYY-MM-DD>                                         |
| Repo     | <frontend-mono \| backend \| plugin-in-app \| multi>  |
| Links    | <specs, ADRs, superseded docs, related PRDs>          |

Fill this before writing code. Keep answers short. Link the filled doc from the PR.

---

## Problem

**What are we shipping?**

One paragraph. The thing itself, not the motivation.

**How do we know it worked?**

Observable outcomes. Something you can check after the merge, not a feeling.

**What's the hard part?**

The real constraint. If there is no hard part, say so and use PRD-lite instead.

**What are we explicitly NOT doing?**

The most important section. List what is cut. Say **cut** or **deferred** for each,
and mean it. Anything revived later needs its own PRD.

---

## Scope

|                     | In  | Out |
| ------------------- | --- | --- |
| Ships together      |     |     |
| Nice later, no date |     |     |

**One contract:** the single sentence a reviewer should be able to repeat back.

---

## Rollout

How it lands. Flags, migrations, order of merge across repos, and the back-out.

## Risks

What breaks if we are wrong, and who notices first.
