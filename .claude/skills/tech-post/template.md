# Template for a technical post

Copy the block below into `drafts/<slug>/draft.md` and fill it in. Lines in
`<angle brackets>` are instructions. Delete them as you go.

Mark each technical term once with the term token, `***term***`. The rule is in
`SKILL.md`.

The headings here are placeholders. Replace each one with a heading that says
that section's point for this post.

```markdown
---
title: "<Sentence case, says what the reader gets>"
date: <YYYY-MM-DDTHH:MM:SS+11:00>
tags: ["<tool name>", "<topic>"]
categories: ["<AI | Engineering | Meta>"]
description: "<One sentence. The pain and what the thing does about it.>"
---

<OPENING. No heading. Three to five sentences.
Start in the moment it hurts. Something the reader has done this month.
Give two or three concrete ways it goes wrong.
Only then name the thing, in one sentence, with what it does about the pain.
A reader who stops here should know what it is and whether it is for them.>

## TL;DR

<One table, six rows at most. Left column is the question, right column is
the answer in one line. Use these rows unless one does not apply.>

| | |
|---|---|
| The pain | <the reader's problem before the tool, one line> |
| What it does | <one line, in the reader's words> |
| What it is | <form: CLI, daemon, library, hosted service, licence> |
| How it works | <the architecture in plain words: what holds the work, what talks to it, over what. No term the reader has not met> |
| Limits of <tool> | <what the tool itself still does not fix, said as a consequence. Name the tool in the label> |
| Skip it if | <the reader this is wrong for> |

## The problem

<This section is new work, not a rewrite of the opening. No product here.
1. The situation. Who is doing what.
2. What goes wrong, as a short scene or a short list of real failures.
3. What it costs. One number or one consequence.
4. What people do today, and the exact point where that stops working.
End on the gap. The next section fills it.>

## How it works

<If there is an architecture, open with a drawn diagram (the diagram
shortcode, never ASCII in a code block) and one line on what can fail without taking the rest down.
Two to four mechanisms. No more. For each one, in this order.
- A bold lead sentence that says which pain it removes and how.
- Two or three sentences on the mechanism.
- One piece of proof. A command, a diagram from the project, or a short
  quote from the docs. Say where it is from.
- One detail worth noticing, if there is one. A limit, an odd choice, a
  trade the authors made on purpose.
If a mechanism removes no pain named in "The problem", cut it.>

## How it compares

<Verdict first, in one or two sentences. Which reader should pick which
option. Then one table, five rows and four columns at most. The last column
is "So what", not a repeat of the cells before it. Compare only against what
the reader already uses. Say whose claims the table rests on.>

## Where it has been used

<One or two cases. For each one.
- The situation, in a sentence.
- What was done.
- The result, with a number or something that can be seen.
- What it cost to get there.
Say whose account it is. The vendor's own example is fine if the post says
so. If Alex ran it, this is where that goes, in first person. If nobody has a
real case yet, cut this section and say so in one line under "What it
costs".>

## What it costs

<Its own section. Do not scatter limits through the post. Write it as a
table, one row per catch, with the detail beside it.
- What has to be installed, run and kept running.
- Where it breaks. The failure the pitch does not mention.
- The security or trust boundary, if there is one.
- What is still unknown or unmeasured.
Plain statements. No softening.>

## What to take from it

<Three lessons at most that are useful even to a reader who never installs
the thing. Each one is a bold sentence that states the lesson, then two or
three sentences on why, with the evidence from this post.>

## Try it

<The shortest path to a first result.
- One code block the reader can paste. Real commands from the docs.
- How long it takes and what the reader should see at the end.
- A lighter path if there is one. No server, no key, no account.
- Next steps as a short list, three to five items, in the order to do them.>

## Is it worth it

<Not a summary. A decision.
Use it if <situation>. Skip it if <situation>. One or two sentences on what
would change that answer. Then stop.>

## References

<A list of the pages the facts came from, primary sources first. Add the date
they were checked. For anything taken from someone else's write up, say which
part.>
```

## Three things that must never be mixed up

A reader confuses these the moment the labels are loose. Keep them in separate
sections and name whose problem each one is, in the label itself.

| Thing | Whose problem | Where it goes | Label it |
|---|---|---|---|
| The pain | The reader's, before the tool | Opening, TL;DR row, the problem section | "The pain, before <tool>" |
| Gaps in the older option | The thing the reader uses today, or the tool's previous version | The comparison section | "Was <old thing> not enough?" |
| Limits | The new tool's own | TL;DR row, the limits section | "Limits of <tool>" |

Never write "the catch", "the cost" or "the downside" with no owner. Say whose.

## Why the sections are in this order

The reader's questions arrive in a fixed order, and the template follows them.

1. Is this my problem? (opening, the problem)
2. What is the answer in one screen? (TL;DR)
3. Why should I believe it? (how it works, how it compares, where it has been
   used)
4. What is the catch? (what it costs)
5. What do I do now? (what to take from it, try it, is it worth it)

A reader can leave after any of the five and still have something whole.

## Where this came from, and what changed

The skeleton is taken from a Chinese write up of Tencent's LoopForge. Its
structure was hook, a summary table, one line on what it does, architecture
features, a comparison table, cases, lessons, getting started, a summary and a
source note. That structure is good and most of it is kept. What changed.

| In the source article | In this template | Why |
|---|---|---|
| The pain gets one opening paragraph | The pain gets the opening and its own section | The reader decides to keep reading on the problem, not on the architecture |
| The one line summary appears three times, word for word | It appears once, in the table | Repeats read as filler and train the reader to skim |
| Limits are spread over the table, lesson four and the summary | One section, "What it costs" | A reader looking for the catch should find it in one place |
| Architecture features are listed as features | Each mechanism names the pain it removes | A feature with no pain attached is a spec sheet |
| The comparison table is eight rows by five columns | Five rows by four, verdict sentence first | A big table late in the day gets scrolled past |
| The ending restates the one liner | The ending is a decision, use it or skip it | The reader has already read the post |
| Five lessons, two of them really limits | Three lessons, limits moved out | Keeps the lessons portable |
| Sections are numbered "SECTION one" to "SECTION seven" | Plain headings that state the point | The number carries no information |

Kept as they were: the TL;DR table near the top, under that name, a figure or command as proof
under each mechanism with a note on what to look at, cases with their cost
stated, the shortest runnable path, and a source note with the date the facts
were checked.
