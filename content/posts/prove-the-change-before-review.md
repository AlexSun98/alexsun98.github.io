---
title: "Proof before review, how an agent shows its change works"
date: 2026-12-22T09:00:00+11:00
tags: ["Agents", "Testing", "Acceptance testing", "Meerkat"]
categories: ["AI", "Engineering"]
description: "Self verification checks an agent's change against each agreed criterion on the running product, on the new code and the old, and hands a person one short report. It is the middle loop of a three loop QA architecture."
---

==When an agent says a change is done, it should hand over proof that a person can read in minutes.== The proof comes from the running product. The checks behind it are agreed and locked before the agent builds, and the agent is not allowed to loosen them to get a pass.

I call that step ***self verification***, and I built a small check runner for it that works on one change at a time and aims to answer inside ten minutes. It is one of three loops, and each loop answers a different question about a change.

- **Agree it** asks what the change should do. I covered it in [The agentic PRD](/posts/click-the-spec-before-you-build-it/).
- **Prove it** asks whether the change does what its ticket asks. That is self verification, and it is what this post covers.
- **Keep it green** asks whether the product still works. I covered it in [Tests that people and agents will actually run](/posts/tests-people-and-agents-will-run/).

## TL;DR

| | |
|---|---|
| The pain | The agent says done and CI is green, but nobody has checked the change against what the ticket asked |
| The architecture | Three loops, one for each question. Agree it before the build, prove it for each change, keep it green on every pull request |
| How it works | A person agrees the checks before the build. The agent builds, the checks run on the real product, and each one ends as pass, fail or could not check |
| Limits of the runner | Only changes a browser can see, and it needs a running copy of the change |
| Worth it when | Agents build the changes and review is what slows you down |

## The problem with a green tick

==A green CI run tells me the product still works, but not whether the change does what its ticket asked.==

| Question | Asked when | Answered today by |
|---|---|---|
| What should this change do? | Before the build | A document, a mockup and a chat thread |
| Does this change do what its ticket asks? | During the build | The agent's own word |
| Does the product still work? | On every pull request | CI |

The suite in CI is the wrong place to answer the middle question. The agent wrote its tests with the code, so a green run is still the agent's own word. A lasting test also often runs on mock data, while proof for a ticket has to come from the running product. And CI gives one result for the whole product, when a reviewer needs one for each thing the ticket asked.

## The architecture, one loop for each question

==Each loop runs at its own moment and hands something to the next.== **Agree it** repeats until a person agrees, and **Prove it** repeats until every check passes or a person stops it. **Keep it green** runs for as long as the product lives.

{{< diagram "qa-three-loops" "Each loop has three steps. A solid arrow is a hand over, the thing one loop passes to the next. A dotted line is a failure going back, a bug to the change or a changed need to the agreement." >}}

None of the three is new, and engineers already have names for them.

{{< rules cols="1" >}}
1. **Agree it** is requirements validation, or shift left. A person agrees the screen, the spec and the ***acceptance criteria***, which are the numbered statements a change must make true. My Meerkat skill does this.
2. **Prove it** is acceptance testing for one change. It is the prove it step of ***ATDD***, acceptance test driven development, where the acceptance tests are written with the customer before the code ([Agile Alliance](https://agilealliance.org/glossary/atdd/)). The agent runs it and a person reads the result.
3. **Keep it green** is ***regression testing*** in CI, which checks that what worked before still works. The team owns it and it lives in the repo.
{{< /rules >}}

### One criterion through all three loops

The loops are designed to share one criterion with one id. Take `rooms-2.1` from [The agentic PRD](/posts/click-the-spec-before-you-build-it/), which says that when a user confirms a room booking, the dialog closes and a message says "Booked".

| Loop | What happens to `rooms-2.1` | What it passes on |
|---|---|---|
| **Agree it** | A person clicks the prototype and agrees the wording, before any code | The criterion and its id |
| **Prove it** | The agent builds the dialog. A check books a room and looks for "Booked", on the new code and the old | The same criterion, now proven, with a screenshot |
| **Keep it green** | A test with the same id joins the suite, so later changes are checked against it | A bug, back to **Prove it**. A changed need, back to **Agree it** |

Each loop trusts the one before it, which saves doing the work twice. It also means a missing loop leaves a gap. Without **Agree it** the agent picks its own criteria, and the proof only shows that it met them. Without **Prove it** the first test for `rooms-2.1` is one the agent wrote for its own change, and nobody has seen it work on the running product. Without **Keep it green** the next change can break `rooms-2.1` without anyone knowing.

**Prove it** and **Keep it green** can look like the same work. Proof for a ticket is made once and read once, while a regression test runs on every pull request and has to be cheap.

## Seven ways the proof can go wrong

==The agent that writes the code also writes the tests that prove it, and when a test fails it can change the test as easily as the code.== That is the first of seven problems the runner guards against. The table shows them on the room booking, where a check looks for the message "Booked".

| Problem | What it looks like | The guard |
|---|---|---|
| The agent marks its own work | The check for "Booked" fails, so the agent edits the check and leaves the bug | **Freeze.** A person locks the checks before the build |
| The check cannot fail | It looks for "Booked" anywhere on the page, and an older booking already says it | **Gate.** Loose checks are refused before the build |
| The wrong build is checked | The test copy still runs old code, so nobody tested the new dialog | **Preflight.** Each round first checks which code is running |
| Set up is slow and breaks | The check clicks through other screens to make a room, and one of them fails | **Fixtures.** The room is made through the API |
| It worked before the change | The old screen already said "Booked", so a pass says nothing about this change | **Before run.** The same checks also run on the old code |
| Not run looks like a pass | The sign in expired and no check ran, so the report shows no failures | **Three results.** Pass, fail or could not check |
| The reviewer cannot see it | The pull request shows code, not the dialog | **Report.** Real screenshots, failures first |

In a trial of an early version of my runner, 51 browser checks covered 19 of the 24 criteria in one story and found 4 failures on 3 of them. One was in a ticket already marked Done. When the trial was written up nobody had ruled on whether it was a real defect, but without the checks nobody would have asked.

## How self verification stops each one

A person freezes the criteria and their checks before the build. From then on each round is plain code with no model in it, and it ends in one of three exit codes.

{{< diagram "prove-one-round" "Read it left to right. Exit 1 sends the work back to the agent, and exit 2 stops for a person." >}}

### Stop the agent marking its own work

An agent that can edit its checks can always get a green one. That is why a person approves the criteria and their checks before the build. The runner then ***freezes*** both, which means it stores a hash and refuses anything that changed. ==The agent may fix how it reaches a screen, but never what the screen must show.==

Only a person may freeze, although that is a rule the agent is told and the runner does not enforce it. The cost is a person's time before every build.

### Refuse a check that cannot fail

A frozen check is no use if it passes on anything, and the ***check gate*** refuses weak ones before the freeze. Here are three of them.

- **It reads the whole page.** "Booked" may already be there from an older booking.
- **It only expects nothing.** "No error is shown" also passes on an empty page.
- **It only sees a request go out.** The server can still answer with errors.

The gate cannot tell when a check reads the wrong element. That happened once in the trial, before the gate existed, and a person caught it.

### Check the right build

A run against yesterday's build looks exactly like a real one. Preflight checks the commit, any uncommitted files and whether the product is fresh, and a round with a problem there cannot pass.

### Keep set up out of the way

Clicking through other screens to make a record is slow, and it can fail for reasons that have nothing to do with the change. The runner signs in once a round and gets its data through ***fixtures***, small scripts that find or make a record through the API. My testing post explains [why not to click everything](/posts/tests-people-and-agents-will-run/#why-not-click-everything).

Fixtures run only on listed hosts, and a control that pays or sends is never clicked.

### Show that it did not work before

==A check that also passes before the change proves nothing about the change.== The ***before run*** plays the same checks on the old code, and a criterion that passes on both counts as missing proof. It needs a running copy of the old code, which the runner does not build.

### Never let not run look like a pass

==A check that could not run is never a pass.== It gets an exit code of its own.

| Exit | Means | What happens next |
|---|---|---|
| `0` | Every check ran and passed | A reviewer reads the report |
| `1` | A check ran and failed | The agent fixes it, then another round |
| `2` | Proof is missing | Stop. A person decides |

Two days after the trial the sign in had expired, none of the 51 checks could run, and the run ended with `2`.

### Let the reviewer see it

A diff does not show what a screen does. The report puts failures first, with real screenshots and the old code beside the new.

## Ten minutes is the target

==I design to a ten minute target, and I have not proved it yet.== It is the limit my testing post uses for a pull request, and it comes from [DORA](https://dora.dev/capabilities/test-automation/), which says feedback from automated tests should take less than ten minutes. It matters more here because an agent may need several rounds before a person sees anything.

{{< diagram "ten-minute-budget" "The top bar is the target. The lower bar opens up one real round, so you can see where its time went." >}}

The checks fitted easily in that round, and signing in took half the time. I have not timed getting a running copy of the change, which I expect to be the largest part. The target assumes a copy is already up, such as a local stack or a warm preview, and it does not cover a cold start.

Each row below removes one kind of waiting. The first is yours to provide, and my runner does the rest.

| Waiting for | Design choice | What it asks of you |
|---|---|---|
| The product to start | Have a copy up before the agent finishes | A local stack or a preview for each pull request, and someone who owns it |
| Test data | Make it through the API, never the screens | A small script for each kind of record |
| Sign in | Sign in once a round and share it | A test account the checks can use |
| Too many checks | Check only what this ticket asks | Trust **Keep it green** with the rest |
| Screens, one after another | Open separate screens in parallel | Checks that do not change each other's data |
| Fixed pauses | Wait for a condition, such as a message | No sleep in any check |

Do not skip preflight or the before run to save time, because they are what make a pass mean something. To find your own number, time a round from the agent saying done to the report being open, and fix the longest part first. Mine had 9 checks and no before run, so a bigger change will take longer.

## Connect the loops so an agent can run through them

==An agent can run through all three loops when each one leaves a file the next can read, with the same ids in it.== My runner covers only **Prove it**, so treat the rest as a design to copy.

| Hand over | What passes over |
|---|---|
| **Agree it** to **Prove it** | The agreed criteria with their ids. Agreeing the page locks the wording, and the checks are locked once they are written |
| **Agree it** to **Keep it green** | Criteria marked for one screen or a whole journey, which become lasting tests. The rest stay with a person |
| **Prove it** to **Keep it green** | Each proven criterion, as a lasting test in the lowest layer that can hold it, or dropped on purpose |
| **Keep it green** to **Prove it** | Shared fixtures that make data through the API, so both loops use the same ones |
| **Keep it green** back to **Prove it** | A failing test that shows a bug. The agent fixes the code |
| **Keep it green** back to **Agree it** | A failing test that shows the need has changed. A person agrees the new criterion first |

With those in place, an agent can take a ticket through in one run.

1. The agent reads the agreed page and writes a check for each id.
2. **A person approves the checks and freezes them.**
3. The agent builds and runs the checks until they pass or it hits your limit. If one cannot run, it stops and asks.
4. It adds a lasting test for each criterion worth keeping, and opens the pull request with the report.
5. **A person reads the report and merges.**

If a kept test fails later, a person decides whether it is a bug or a changed need.

## Where self verification fits, and where it does not

It fits changes you can see, built by agents and reviewed by people. It does not fit changes with no screen.

| Situation | Fit | Why |
|---|---|---|
| A change that shows on a screen | **Good** | This is what it is built for |
| An agent builds, a person reviews | **Good** | The freeze and the before run answer the reviewer's two biggest doubts |
| Single sign on, feature flags | **Workable** | Each product writes one plugin for them |
| Many agents at once | **Unproven** | It has only run on one machine, and keeping the data of parallel runs apart is not solved |
| Evidence for an audit | **Gap** | The reports are kept outside the product's repo |
| Data from an outside party | **Poor** | It needs a test double, or a status the API can set |
| A batch job or a migration | **No** | There is no screen. Write a normal test |

## What to take from it

==Agree what done means before the agent builds, because otherwise the agent that wrote the code also decides what done means.== Then run the same checks on the old code and give missing proof its own result, so that a pass tells you something about the change.

## Try it

This is a guideline, so use the agent and the test runner you already have, and start with one small ticket that changes a screen.

| Step | Who | Done when |
|---|---|---|
| Agree the criteria | You | Each one has an id, and you have approved it |
| Write the checks | Agent | Each id has a check that looks in one place |
| Run them on the old code | Agent | Each one fails at the thing it checks, not earlier |
| Lock them | You | A changed check or criterion cannot go unnoticed |
| Build and run | Agent | Every check passes, or the agent stops and asks |
| Review | You | You have read the result for each id before the code |

For reference, here is the agent's side written as general rules. Treat them as a starting point and adapt them to your team.

```text {title="general rules for the agent"}
1. Start only from approved criteria.
2. Write one check for each criterion,
   and make it look in one place.
3. Run the checks on the old code first,
   and report any that pass.
4. Never change a criterion or a check
   after it is locked.
5. When a check fails, fix the code. If
   the check is wrong, stop and ask.
6. Never report a check that did not run
   as a pass.
7. Show a result and a screenshot for
   each criterion, and name the commit.
8. Keep each proven check as a lasting
   test, or say why not.
```

An instruction to an agent is only a request, so rule 4 needs something behind it. A git tag on the commit you approved will do, with a CI step that fails when the locked files differ from it, as long as the agent cannot move the tag.

## Is it worth it

- **Yes** when agents build the changes and review is what slows you down. You gain trust and a short review more than speed.
- **Yes** when the team can reach a test environment and its API can make test data.
- **Maybe** for a small team that writes its own changes and has a fast suite it already trusts.
- **No** where no running copy can be made for each change.

## Glossary

Hover a dotted term in the text to see its meaning. Click it to jump here.

| Term | Meaning |
|---|---|
| acceptance criteria | Numbered statements a change must make true, agreed before it is built |
| ATDD | Acceptance test driven development. The acceptance tests are written with the customer before the code |
| before run | The same checks played on the code from before the change, to show they can tell old from new |
| check gate | A step that reads every check before the freeze and refuses the shapes that pass on anything |
| fixtures | Small scripts that find or make test data through the product's API |
| freezes | Stores a hash of the approved criteria and their checks, so a run refuses anything that changed after approval |
| regression testing | Tests that check everything that worked before still works after a change |
| self verification | An agent proving its own change against agreed criteria, with checks it is not allowed to weaken, for a person to read |

## References

Checked on 22 December 2026. The runner, the trial and the round timings are not public.

- [Agile Alliance, ATDD](https://agilealliance.org/glossary/atdd/)
- [DORA, test automation](https://dora.dev/capabilities/test-automation/)
- [Meerkat on GitHub](https://github.com/AlexSun98/meerkat)
- [The agentic PRD, one file you can click and an agent can build from](/posts/click-the-spec-before-you-build-it/)
- [Tests that people and agents will actually run](/posts/tests-people-and-agents-will-run/)
- [Delivery quality with AI agents, define, verify, recover](/posts/the-delivery-loop/)
