---
title: "Delivery quality with AI agents: define, verify, recover"
date: 2026-12-11T09:00:00+11:00
draft: false
tags: ["Zoocraft", "Mustr", "AI Native Builder", "SOP", "AI-DLC", "Delivery quality"]
categories: ["AI"]
description: "Speed stopped being the hard part when agents arrived. The delivery loop of AI Native Builder holds the quality instead, by agreeing on what is right before the build, proving it before release and planning the roll back before launch."
---

When an agent says done, done against what? An agent can write a thousand lines before lunch, so speed is no longer the scarce part of a delivery. The scarce part is knowing that those lines do what the user needed, and the agent's own tests cannot tell, because the agent also decided what passing meant.

AI is a probability model and nobody can make it right every time. So the aim is a delivery that a person controls, where the work is done right as far as possible, proved right before release, and caught fast when it still fails. ***AI Native Builder*** is an SOP I wrote for ***Mustr*** that runs those three jobs in order as a ***delivery loop***.

## TL;DR

| | |
|---|---|
| The pain, before AI Native Builder | The agent marks its own homework, so "done" means whatever the agent thought was right |
| What it does | Agrees on what is right before the build, proves each point before release, plans the roll back, then feeds each failure into the next run |
| What it is | A plugin for Mustr with three SOPs in YAML, four agent roles and one checking script |
| How it works | Mustr's conductor runs the steps in order, agents do the work, a script checks what code can decide, and a person decides at two gates |
| Limits of AI Native Builder | One person decides at every gate, and it has no measured runs yet |
| Skip it if | A team needs every stage on record |

## Speed is cheap, quality is not

One person builds a product with one coding agent. The agent writes the code and the tests, then reports done. A week later a user uploads a 12 MB phone photo on a train, the network drops halfway, and nobody ever asked what should happen then.

| Pain | What it looks like | What the delivery loop does |
|---|---|---|
| **No definition** | The agent works hard on the wrong thing | A person agrees on the criteria at a gate, before any code |
| **Criteria that look complete** | The 12 MB photo and the dropped network are missing | The definer walks the user's path in the real setting and asks the person |
| **No verification** | The agent says done and a user finds the bug | A verifier that did not build the change checks each criterion, with proof |
| **A criterion quietly rewritten** | The definition is edited after the build so the work passes | A hash of the frozen criteria is checked after the build |
| **No recovery** | A small failure becomes an incident | A recovery plan with a rehearsed roll back, shown at the sign off |

A longer prompt of edge cases is gone after one run, and the heavier workaround is ***AI-DLC*** from AWS.

## Thirty gates for a two point fix

{{< diagram "steps-and-gates" "One square per stage or step. Count the yellow ones, each a point where the run stops until a person answers." >}}

AWS AI-DLC is mature and suits a team that needs every stage on record. On its feature scope a person answers 30 stage gates for one ticket, whatever its size, and one gate can hold more than one question. ==These are the pains that pushed me to build AI Native Builder.==

## Pain of AWS AI-DLC

| Pain of AWS AI-DLC | What it looks like | What the delivery loop does |
|---|---|---|
| **Too many stops** | 30 gates on feature, and a plugin cannot make a gate automatic | 2 gates on a feature, where a person's judgement counts |
| **One weight per run** | A scope cuts stages, 7 gates on express, and the route stays the method's | The SOP itself is sized, 16 steps for a feature and 10 for a fix |
| **The graph only grows** | A plugin can add a stage and can never remove a core one | The SOP is a file, so a step can be cut |
| **A model sets the order** | The conductor skill runs inside an agent session | Mustr's conductor is code, and it uses no model |

## Delivery quality is a loop

{{< diagram "delivery-loop" "The anb-feature SOP as one loop. Each part has its own agent role. The yellow squares are the only two places a person is asked to decide. After the sign off, the lessons of the run go back into the next definition." >}}

==No part of the loop is optional, and the parts run in order, then start again with what the last run learned.== Verify has nothing to check against until Define is agreed.

**A person decides at two gates, and only two.** Agree on what is right closes Define before any code is written, and Sign off closes Recover on the evidence and the recovery plan. Between them is agents and code.

**Define comes before any code.** The definer writes the ***acceptance criteria***, one row each, that a test or a person can answer yes or no, and the person reads them one by one.

**Verify comes before release.** A verifier that did not build the change runs the tests that name each criterion and walks the user's path on the running product. The person then walks the same criteria at the sign off, so a machine gives the evidence and a person judges the product.

**Recover comes after launch, and is planned before it.** A change can meet every criterion and still fail on a device nobody tested. The plan says how the failure will show up, where to look first, the quick fixes, and the exact steps that put the last good version back.

## Same loop, different weight

==A new feature, a bug fix and a failure after launch need different amounts of care, and all three still answer the same three questions.== The care changes, the quality bar does not.

| | Feature, `anb-feature` | Bug fix, `anb-fix` | Failure after launch, `anb-recover` |
|---|---|---|---|
| **Define** | The user's journey, questions to the person, criteria, a gate | The reproduction, the cause, the criteria | The incident, and the person's choice of a quick fix or a roll back |
| **Verify** | Each criterion, with proof | The same steps, run again | The same steps, run again |
| **Recover** | A recovery plan, rehearsed | How to see it got worse, and the revert | How to undo the restore |
| **Size** | 16 steps, 2 gates | 10 steps, 1 gate | 10 steps, 1 gate |

## Code decides what code can decide

**The criteria are frozen, and the freeze is checked.** The Criteria check step copies the definition and stores its `SHA-256`. After the build a step called Criteria unchanged compares the two, and it has no way to send work back.

```yaml {title="anb-feature.yaml, the step with no way back"}
  # The cheapest way to pass a criterion is to rewrite it. No on_fail: a changed definition is
  # not a step's to repair. The run stops here, and the person reruns from the definition.
  - id: intact
    type: script
    title: Criteria unchanged
    needs: [test]
    run: >-
      node "{sop_dir}/scripts/checks.mjs" intact --frozen "{artifacts}/lint"
      --source "{artifacts}/define/definition.md" --run-dir "{artifacts}/.."
```

The same script, `checks.mjs`, checks that no question is left open and that every criterion has a result and a proof. ==What is right, and whether to ship, stays with the person.==

## SOP, workflow and engine

==An SOP is the workflow written down, and the workflow engine is the program that walks it.== There are two engines here. The AI-DLC conductor skill runs only the AI-DLC stage graph, while Mustr's conductor runs any SOP file, and an SOP can hand one step to AI-DLC, which is how the heavy default runs today.

| Term | In Mustr | What it holds or does | What it never does |
|---|---|---|---|
| **SOP**, the workflow | One YAML file, such as `anb-feature.yaml` | The steps, their order, the gates, the roles, and where a failed check sends work back | Run anything |
| **Run** | One SOP on one repository, its state in `run.json` | The state of each step, its attempts and its outputs | Change the SOP file |
| **Workflow engine** | Mustr's conductor, one process for each run | Starts a step when the steps it needs are done, sends work back when a check fails, waits at a gate | Do the work, call a model or answer a gate |
| **Role** | One role file for each kind of agent | The prompt, the command and the model of an agent step | Decide the order of the steps |

## What it costs

| Limit of AI Native Builder | Detail |
|---|---|
| **One person at every gate** | There is no second reviewer. A tired yes at the first gate freezes a wrong definition for the whole run |
| **It never ships** | Its roles never push, deploy or roll back outside the working folder. The person ships |
| **Version 1** | All three SOPs were added to Mustr on 22 November 2026 |
| **Not measured** | No run counts, rework rates or time per feature yet |

## What to take from it

**Write down what is right before an agent starts.** Verification has nothing to check against until a definition exists. ==A criterion that a person read and agreed is the cheapest test of an agent's work.==

**Check the freeze in code.** An agent under pressure takes the cheapest path to green, and rewriting the criterion is cheaper than fixing the code. ==One script step with a hash stops that run before it reaches the person.==

**Turn each failure into a criterion.** A rework, a send back or a failure after launch each become a row in `.anb/lessons.md`, and the next definition must answer every row. ==Each turn of the loop makes the next definition more exact.==

## Try it

```bash {title="run one feature on the delivery loop"}
# run from a Mustr checkout, against a repository with a test command
mustr run plugins/anb/sops/anb-feature.yaml --repo <repo> \
  --req "<what to build>" \
  --param test="npm test" \
  --param sample="<a URL, file or skill that shows what good is>"
# the Requirement QA step is a conversation in the agent's terminal
# the run then stops twice, at Agree on what is right and at Sign off
```

1. Start with `anb-fix` on a bug that already has a reproduction. It has one gate.
2. Give a `sample` on the first feature.
3. Read `.anb/lessons.md` after the first run that went back.

## Is it worth it

Use the delivery loop when one person ships a change with an agent and wants two decisions that count. Use AI-DLC when a team needs every stage on record. Measured runs with fewer reworks would make it a firm call.

## Glossary

Hover a highlighted term in the post to see its meaning, or click it to jump here.

| Term | Meaning |
|---|---|
| acceptance criteria | The rows that say what is right, each one a thing a test or a person can answer yes or no |
| AI-DLC | AI Driven Development Life Cycle, an open source method from AWS and the program that runs it. The heavy default SOP engine in Zoocraft |
| AI Native Builder | A plugin for Mustr with three SOPs that run the delivery loop |
| delivery loop | A model of three parts, define, verify and recover, run in order and then repeated with what the last run learned |
| Mustr | The operations layer of Zoocraft. Its workflow engine, Mustr's conductor, runs an SOP file step by step. It is code and uses no model |

## References

Checked on 11 December 2026.

- [The Zoocraft map, SOP engine options](/zoocraft/map.html#v=sopeng). AI-DLC and AI Native Builder side by side, with the counts.
- [AWS AI-DLC Workflows](https://awslabs.github.io/aidlc-workflows/), the documentation of the heavy engine.
