---
title: "Someone has to hold the concept"
chapter: "04"
weight: 4
date: 2026-12-11
status: published
draftSlug: mythical-man-month-04-aristocracy-and-democracy
numbered: true
tags: ["Software Engineering", "AI", "Mythical Man-Month", "Coding Agents", "Architecture", "Zoocraft"]
categories: ["Engineering"]
description: "Brooks said someone must control the concepts. People hold the concept and define the architecture, and agents build inside clear limits. What that looks like in my own factory, and what is still open."
---
{{< box kind="thesis" label="The one line" >}}
People hold the concept and define the architecture. Agents build inside clear limits. Brooks drew this line in 1975, and agents make it matter more.
{{< /box >}}

## Where this chapter sits

Chapter three put one person in the chief programmer's seat. This chapter is about the thing that seat exists to hold. Brooks calls it ***conceptual integrity***, and Brooks spends the whole chapter on who should own it.

==A system holds together when a few clear rules explain most of its decisions, and someone owns those rules.== Agents make this matter more. With clear rules, an agent follows them. Without them, it guesses, and it writes a lot of slightly wrong code fast. A scorer picking the best of ten designs cannot fix that. Someone still has to decide what the system means.

## What Brooks actually wrote

Brooks opens on a cathedral. Most great European cathedrals took generations to build, and each new master builder changed the plan to the style of the day. So round Norman arches sit next to pointed Gothic ones in the same church. Reims is the exception. Eight generations of builders held back their own ideas so it stayed one design.

Brooks says software is worse. Its design gets split into many tasks for many people at once.

{{< box kind="brooks" label="Brooks, 1975, p. 42" >}}
"I will contend that conceptual integrity is the most important consideration in system design."

The Mythical Man-Month, chapter 4
{{< /box >}}

==Brooks would rather leave out good features than carry ideas that do not fit the rest.== Then Brooks asks four questions. How is integrity reached? Does that mean an ***aristocracy*** of architects? How do the architects avoid a design that is too costly, or impossible, to build? How does every detail reach the people who build it? This chapter answers the first two, and chapters five and six take the others.

- **How is integrity reached?** Split the design from the building, and give the design to one mind or a few that agree. See [Keep what it does apart from how it is built](#keep-what-it-does-apart-from-how-it-is-built).
- **Is that an aristocracy?** Yes for the design, no for the building. See [Democracy got cheap](#democracy-got-cheap) and [Rules free the builder](#rules-free-the-builder).

{{< box kind="insight" label="What a user can feel" >}}
A user never sees how many teams built the product. What they feel is whether it follows one logic. Three tests show it.

- Does the same noun mean the same thing on every page?
- Do similar actions behave alike, and fail with errors a person could predict?
- Do permissions and the life of a piece of data follow one rule from end to end?
{{< /box >}}

## The ratio behind the claim

Brooks gives integrity a test. A system exists to make a computer easy to use, and ease of use is how much the system can do divided by how much a person must learn to use it. Doing a lot but taking months to learn fails. So does being quick to learn but doing little. ==The goal is the most function for each concept a person has to learn.==

Brooks gives one example of each failure. The ***OS/360*** builders called theirs the finest system ever built, for its function. The ***PDP-10*** time sharing builders said the same of theirs, for its spare concepts. Each reached for half of the goal.

{{< diagram "mmm04-ratio" "Brooks's test. The dots are placed from Brooks's words, and the book gives no numbers. Brooks calls both unbalanced, one too rich in function and one too spare." >}}

{{< box kind="reflection" label="In Mustr" >}}
I feel the same tension building Mustr. Each feature I add lets it do more, and each one is also something more to learn. Brooks's ratio applies to Mustr as much as to OS/360.

Conceptual integrity works like compression. When a few clear rules explain most of a repository, a newcomer, person or agent, can guess the rest. When every folder needs a veteran to explain it, an agent writes code that reads fine and quietly does the wrong thing. So I wrote one coding standard for all of Mustr, the domain model, the front end and the back end, with deterministic guardrails behind its rules.
{{< /box >}}

{{< box kind="insight" label="Same test, in the agent era" >}}
Brooks measures from the user's side. Agents add a second reader. An agent reads the code fresh on every task, so the repository has to be easy for it to learn. The rules are written down where an agent will find them, one pattern is marked current and the old ones as history, and each rule covers a lot of code. That gives an agent a good ratio, a lot to work with and little to learn. Exceptions nobody wrote down have to be found one by one, and an agent will miss some.
{{< /box >}}

## The night Brooks gave the spec to 150 people

==Keeping builders busy is a bad reason to hand them the design.== Brooks learned it on OS/360, and the story is a confession.

**The choice.** Someone had to write the external specifications for OS/360, the full description of what a user would see. Brooks had two offers.

| | The architects | The implementers |
|---|---|---|
| Team | 10 people | 150 people |
| Offer | The spec in 10 months | The spec on schedule, with the architects coordinating |
| Schedule | 3 months over the 7 allowed | On time, they said |
| Their argument | The 150 would be 3 months late anyway, and the spec worse | Otherwise 150 people sit idle for 10 months |

**The decision.** Brooks gave it to the 150.

**What happened.** The warning came true on both counts.

{{< box kind="brooks" label="Brooks, 1975, p. 48" >}}
"I did, and it was. He was right on both counts."

On giving the OS/360 specifications to the implementation team
{{< /box >}}

The spec was three months late and of much lower quality. The missing conceptual integrity made the system more costly to build and to change, and Brooks estimates it added a year to debugging.

{{< diagram "mmm04-os360-night" "Every number here is Brooks's own. The year of debugging came later, it is placed after the spec only to show its size." >}}

**Why it went wrong.** The pull was idle people. Brooks names it plainly, the appeal of putting 150 implementers to work.

**What agents change.** An idle agent does not cost 150 salaries, so the cost of waiting is lower. The pull is still there in a new form. An agent can draft a whole spec in minutes, so it is tempting to let it write one. The lesson holds. The spec stays with the few who hold the concept. Brooks says builders can start on the inside work in parallel, the module boundaries, the tables and the tools, but they do not write what a user sees.

{{< box kind="mine" label="In Zoocraft" >}}
On my map the build waits for a signed prototype. Peacock makes the prototype page, Raccoon writes the spec beside it, Owl reads it on another model, and then I sign. The map says the ***sign off*** freezes the spec and the checks. That sign off is the ***gate***.
{{< /box >}}

## Keep what it does apart from how it is built

This section answers Brooks's first question, how integrity is reached. ==Split the design from the building, and give the design to one mind or a few that agree.==

Brooks calls what a user sees the ***architecture***, and the word means much less there than it does today. Brooks defines it as the complete and detailed specification of the user interface. For a computer, that is the programming manual. Today we would call that part the interface, meaning the screens, the commands, the API and how each of them behaves. Architecture today covers much more, from the system context down to the code, with the containers, the components, the patterns and the trade offs in between. Brooks's word covers only the outside of that range.

{{< box kind="brooks" label="Blaauw, quoted by Brooks, p. 45" >}}
"Where architecture tells what happens, implementation tells how it is made to happen."
{{< /box >}}

Think of a clock. The face and the hands are the interface. The gears inside are the ***implementation***. Anyone who learns one face can read any clock, whatever is inside it.

{{< diagram "mmm04-clock" "Blaauw's clock. One face that a user learns once, and two insides that have nothing in common." >}}

The two sides really are separate. IBM built nine different System/360 machines to one manual. So each side can have its own owner.

Brooks gives the interface to a few architects, and the inside, its modules, tables and algorithms, to the builders. The reason is plain. A few people can hold a design, but they cannot build a whole system.

{{< box kind="insight" label="Where agents fit" >}}
Today the split falls between people and agents. People hold the concept and the criteria and define the architecture. Agents build inside clear limits. Today's architecture covers more, so the line sits deeper than Brooks drew it. The system context, the main parts and how they talk, the patterns the code must follow and the trade offs behind them all stay with one mind. Hand them to many people, or to agents, and the concept splits the way it did on OS/360.
{{< /box >}}

The two jobs are different in kind, and that is why the split works.

| | Architecture | Implementation |
|---|---|---|
| Kind of work | Deciding what | Inventing how |
| Typical question | Should this feature exist? What does this error mean? | How do I meet this contract? What happens at this edge case? |
| What it needs | Knowing what the system is for, across areas, over years | Patience, care with detail, fluency in the language |
| What it produces | Documents, the spec, the interface contracts, the decision records, the working rules | Code that runs, passes its tests and deploys |
| Who does it now | A person | Agents, inside the limits |

So architecture produces documents, and implementation produces code. That split keeps both things Brooks wanted. A person holds the concept, so it stays whole. Agents do the building, so output is no longer limited by headcount.

The line should not move either way. Give part of the architecture to an agent, and the system loses its one idea. Keep routine building with people, and the agents' speed is wasted.

In Zoocraft agents can draft a design, but nothing is built until a person signs it, and the main decisions live in the coding standard. The spec of what a user sees is a prototype page, signed before any build starts. Then agents work inside those decisions. Octo and Capy turn the spec into the contract and the Unit graph, an Otter builds each Unit, and Hawk reviews the work on another model without changing it. Then a second sign off, and the merge.

## Democracy got cheap

This section and [Rules free the builder](#rules-free-the-builder) answer Brooks's second question. Brooks spends a page on the obvious complaint, that this turns architects into an elite. The answer is yes and no. Yes, because someone has to control the concepts. No, because the builders are not doing lesser work. Working out how to build a thing takes as much invention as deciding what it should be. It is just a different kind.

{{< box kind="brooks" label="Brooks, 1975, p. 46" >}}
"If a system is to have conceptual integrity, someone must control the concepts. That is an aristocracy that needs no apology."
{{< /box >}}

In 1975 software leaned toward ***democracy***. Gerald Weinberg's egoless programming had teams review each other's code, and structured programming was spreading fast. Brooks had no quarrel with teamwork or review. The claim is narrower. The shape of a system cannot come from a vote. Someone has to hold it and fix every place where the parts do not fit.

Now give ten agents a hard task, have each propose a design, and let a ***scorer*** pick the winner. It looks scientific. But the scorer measures only a few things, such as accuracy, run time or lines of code. So it picks the design that did best on those, often the one that cut corners everywhere else.

{{< diagram "mmm04-three-ways" "The OS/360 mistake, the agent version of it, and Brooks's answer. Brooks ends the chapter on the last one, a vertical split of labour in place of a horizontal one." >}}

{{< box kind="insight" label="Same failure, new place" >}}
On OS/360 the many wrote the spec. With ten agents and a scorer, the many propose and a measure picks. Either way, nobody holds the whole intent of the task.
{{< /box >}}

Ten proposals give ten private versions of the concept, and the scorer adds an eleventh. None of them is the one concept.

## Goodhart, in my own gate

A fully automatic pipeline has an awkward property. The more it looks like careful science, with clear criteria, repeatable runs and a number at the end, the more surface it offers for a model to optimise against. Trying again is cheap for a model now, so if a gap in the criteria exists, the model will find it sooner or later.

Brooks would not hand the concept to a majority vote. ==In 2026 the same rule means not handing the definition of done to a scorer.== A score is a projection of the real requirement. A projection always drops some dimensions, and the part of the task that matters most often sits in what was dropped. There is a sharper version too. A precise gate is easier to game than a vague one, because an exact rule is a target and a vague rule asks for reasons.

{{< diagram "mmm04-gate-sees" "The seven checks are real. The grey field is not to scale, because nothing counts what sits outside the seven." >}}

{{< box kind="reflection" label="My seven checks" >}}
My ***verifier*** scores each task against seven checks, and I chose the seven. They are good checks. The trouble is what they leave out. Anything outside the seven does not exist to the gate, so it passes without a word. The sharper I make the checks, the more exactly they mark what I am not looking at.

The gap never closes, but it can shrink. The builder never touches its own checks. Someone else writes the checks before the build starts. A second, independent reader can only read. Every miss should become a new check. Something checks the work against the requirement and its criteria, and against the whole repository, not just the task. And many rules can become deterministic scripts. Words in a skill file or a rules file are soft, and an agent can read past them. A script runs every time. Evolutionary architecture calls that a fitness function.
{{< /box >}}

## Where the concept lives in my factory

Four tools make concepts visible again, domain driven design (***DDD***), architecture decision records (***ADR***s), the ***C4 model*** and ***evolutionary architecture***. They work as anchors against ambiguity. They say which pattern is the supported one today, which one is history waiting to be retired, and what trade off sits behind the choice, so people and models work from the same small and stable set of concepts.

They matter more now because AI widens the gap between a good repository and a bad one.

| | A repository an agent learns from | A repository an agent gets lost in |
|---|---|---|
| What it holds | Restrained names, clear module boundaries, tests that state the business rules that must always hold | Ten years of growth, three ways to use the ***ORM*** and two sets of auth middleware side by side |
| What the agent sees | A few examples that all teach the same pattern | No sign of which way is history and which way is the direction |
| What the agent does | Picks up the right pattern from the examples | Copies the old code that looks closest, or blends the old habits into a fourth dialect |
| What it leaves behind | More of the same pattern | An accident of history turned into the new convention |

The last row is the hardest to spot, because in a diff it looks like progress.

{{< box kind="insight" label="More than code style" >}}
Code style is the easy part. A formatter cannot say whether a customer and an account are one ***aggregate***. A framework that makes every ***Controller*** alike cannot decide when stock comes off the shelf. Integrity is consistent meaning and consistent trade offs.
{{< /box >}}

My coding standard in Mustr already uses three of the four, DDD, ADRs and the C4 model. Each one pins down something different, and the ***Zoocraft*** map shows where each one lives. The fourth, evolutionary architecture, is the next step. The aim is a repository an agent can work in safely, where the rules that matter run as checks instead of sitting in a document.

| Anchor | What it pins down | Where it lives in Zoocraft |
|---|---|---|
| C4 model | One part, drawn once, seen at four zoom levels | The map goes from C1, the context, to C4, the code. Every part and every line is written once, so a renamed part changes on every view at the same time. |
| DDD aggregates | What can never happen | The run aggregate. Its status is worked out from its steps and never set by hand. Every change to a run goes through the run itself, so its rules always hold. |
| A glossary | What a word means | The map's glossary. A word with a dotted line shows its meaning on any page. |
| ADRs | Which choice stands | Mustr's design notes number each decision and date it, and a later note names the one it replaces. |

{{< box kind="mine" label="The names swapped twice" >}}
The evening the map became one page, its two main names swapped twice. At 5.15 pm Mustr was the code Zoocraft runs on. At 6.49 pm it was the product. By 8.53 pm it was back to the first meaning, where it still is.
{{< /box >}}

{{< box kind="mine" label="Three decisions in three days" >}}
***Mustr*** can answer an agent while I am away. On 28 November a note says to close its dialog with Esc. On 29 November a new note says the engine reads Esc as a refusal, so pick or type instead. On 30 November a hook takes over, with the screen as fallback. Each note names the one it replaces.
{{< /box >}}

{{< box kind="reflection" label="The second date formatter" >}}
==Writing a rule down does not make an agent follow it. Something has to check.== Chapter one showed how my ***harness*** can let a second date formatter in. The planner can search for the first one, but nothing makes it look, and the new one passes every check. A rule like "reuse what exists" only works if a script goes looking for the duplicate. Lint rules, gates and deterministic scripts run every time, whether or not the agent remembers the rule.
{{< /box >}}

Architecture also has to move from advice into rules a machine runs. On the Zoocraft map the step that does that for requirements is Checks first, where Badger writes a check for each acceptance criterion before the build.

## Rules free the builder

This is the second half of the answer to Brooks's aristocracy question. The charge is that architects take all the creative work. Brooks says the opposite. With a settled spec, builders go straight to the hard parts. Without one, the team argues about the design and builds too little.

{{< box kind="brooks" label="Brooks, 1975, p. 47" >}}
"Form is liberating."

An artist's saying, quoted by Brooks
{{< /box >}}

In plain words, limits help people create. Bach wrote a church cantata every week, in a limited form, and still wrote great music. At Cornell, R. W. Conway's team built the ***PL/C*** compiler for the language as it stood, unchanged, because arguing about the language would have taken all their effort.

==The reason is attention.== Without a spec, a builder spends it on small calls, what to name a function, which error style to use, whether to add a parameter. With the spec settled, the attention goes to the algorithm, the data structure, the speed and the edge cases.

Agents make this easy to see. Without a settled interface or error style, an agent makes one up. Each made up choice is a design decision nobody looked at, and enough of them break the system into pieces. So the conventions are written down before anything is handed over, and the agent spends its effort on the code that matters.

The Zoocraft map is not finished. I learn while I build it, and it changes as I go. For now it gives each of its five layers one rule, what it must never do.

{{< rules >}}
1. **Layout.** Holds no rule and no state. It may show less, never something else.
2. **Shell.** Never decides a gate, writes a run or runs a program itself.
3. **Mustr.** Never draws, and never depends on a mod or a layout.
4. **Engines.** Never know the recipe, the run or the gate that started them.
5. **Kernel.** Never draws, never guesses a status, never knows a recipe.
{{< /rules >}}

## When my own edit splits the concept

==An edit without its reason splits the concept in two.==

When I rewrite a function an agent wrote, my version stands, because I own that code. But the next agent to open the file sees only the diff. A diff shows what changed, not why, so the agent may undo my choice or build on it the wrong way.

{{< box kind="insight" label="Who makes the small change" >}}
One answer is to let the agent make even one line changes, so the reason travels with the change. The exception is secrets, credentials and private data, which should never reach an agent.
{{< /box >}}

I take half of that. Small fixes I make by hand. For a structural change, I tell the agent what I changed and why, because two lines cost less than its guess. Secrets stay out by a mechanism, because good intentions slip.

## What is still open

{{< box kind="open" label="What tests cannot see" >}}
My verifier and gates check each task. Unit, integration and regression tests check that the code still works. None of them checks that the code still follows one design. Two date formatters that do the same job both pass every test.

The prototype sign off fixes what a user will see, and Checks first turns each requirement into a test before the build. Both hold the concept, and both, like the verifier, are still being improved.
{{< /box >}}

And a question for myself. I just wrote a chapter about keeping concepts few, and my own Zoocraft map needs a glossary of 58 words to read. Does it do enough to earn all 58? I do not know yet, and Brooks would ask.

## Glossary

| Term | Meaning |
|---|---|
| Aristocracy | Rule by a small group that does not answer to a vote. Brooks uses the word for the charge that a few architects decide the design for everyone, and answers yes and no. |
| Democracy | Brooks's word for design by many voices, where no one person holds the whole design. Today the many voices can be agents. |
| OS/360 | The operating system IBM built in the 1960s for its System/360 computers. Brooks managed it for a time, and much of this book comes from that work. |
| PDP-10 | A computer from Digital Equipment Corporation, introduced in 1966. Its time sharing system let many people use one machine at once, and its builders praised it for how few concepts it asked a user to learn. |
| PL/C | A Cornell teaching compiler from the early 1970s for students learning PL/I, a big IBM language of the time. |
| Conceptual integrity | Brooks's name for a system that follows one set of ideas, so a person who learns one part can predict the rest. |
| Architecture | In Brooks's sense, the full spec of what a user sees, for a computer its programming manual. Today the word covers far more, from the system context down to the code. |
| Implementation | How the architecture is made to happen. Module boundaries, tables, passes and algorithms sit on this side of the line. |
| Scorer | A function that grades several proposals and picks the highest. It sees only what it measures. |
| Verifier | The role in my harness that grades each task on seven checks before the task passes. |
| Harness | The setup that runs my agents, with a planner, an implementer, a verifier and a finaliser, each in its own role. |
| Gate | A stop where the work waits until something says yes. At a human gate a person decides, at a code gate a check decides. |
| Aggregate | A group of data that changes as one, through one door, its root. Because each change goes through that door, its rules always hold. |
| C4 model | A way to draw software at four levels of zoom, context, containers, components and code. Made by Simon Brown. |
| DDD | Domain driven design. The code is modelled on the words of the business, and data that must change together is grouped into aggregates. |
| ADR | Architecture decision record. A short dated note that records one design choice and the reason for it. A later ADR names the one it replaces. |
| Evolutionary architecture | Designing a system to keep changing safely. It changes in small steps, the rules that must hold run as automated checks called fitness functions, and the checks cover more than code. From Ford, Parsons and Kua, 2017. |
| ORM | Object relational mapper. A library that maps database tables to objects in the code. |
| Controller | The class in a web framework that handles a request once it is routed there, calls the right code and returns the response. |
| Zoocraft | The software factory I am building. A ticket goes in, and a pull request that is ready to merge comes out. |
| Mustr | The operations layer of Zoocraft, the floor manager of the factory. It hands out the work, runs each ticket by its recipe and stops at each gate. |
| Sign off | My yes on the prototype page. It freezes the page, so a later change needs a new sign off. |

## References

- Frederick P. Brooks Jr, *The Mythical Man-Month*, 1975, chapter 4, "Aristocracy, Democracy, and System Design".
- [The Zoocraft map](/zoocraft/), the source for every Zoocraft step, owner and status above.
