---
title: "The agentic PRD, one file you can click and an agent can build from"
date: 2026-12-12T09:00:00+11:00
tags: ["Meerkat", "Agent skills", "Prototype", "Requirements", "Design systems"]
categories: ["AI", "Tooling"]
description: "Meerkat puts a clickable screen, its spec, its acceptance criteria and every open decision in one offline file, so a person checks the work before an agent builds it."
---

A product requirement lives in a document. The screen lives in a design tool. The open questions get argued in chat, and only some of the answers reach the document. The three drift apart, and an agent that builds from the document sees a third of the picture.

***Meerkat*** is an ***agent skill*** that puts the clickable screen, its spec and every open question into one offline HTML file. A person checks the file before anyone builds. Each function on the screen has a number, and one click on it opens that function's spec. A meerkat stands up and looks around before the group moves, and this is that look.

## TL;DR

| | |
|---|---|
| The pain | The screen, the spec and the open questions live in three places, so they drift |
| The best part | Each function has a ***number badge***. One click opens its spec card, and a dot marks a decision still open |
| What it does | Builds one page with a prototype made from real components, its spec beside it, and a list of decisions waiting for a person |
| How it works | The agent writes two source files, a script builds the page, people review in the browser, and a short review text merges back |
| Scope today | React design systems, checked in Chromium. The agent labels every guess, and a person makes each decision |
| Skip it if | The requirement is one field on one screen |

## The pain, before Meerkat

==A requirement, a screen and a list of questions each have a home, and the homes do not talk to each other.== The requirement is a document, the picture is a mockup, and the questions are argued in chat. Some answers reach the document later. The reasons stay in the thread.

Take a meeting room booking requirement from the Meerkat job test, where a fresh agent gets only the skill and the requirement. It ends with two open points. Can staff see each other's bookings? Can the office manager cancel someone else's? The agent has to build something, so it picks. On an earlier requirement, the first three runs each ended with 11 or 12 such questions in the agent's log. None reached the page.

Many hosted prototype tools make the screen fast and have no spec. Many PRD tools write the spec and show no screen. Nothing ties a line of the spec to a control, and nothing lists what is still open.

| Pain | What it looks like | What Meerkat does |
|---|---|---|
| Open questions | Argued in chat, only some answers reach a doc, and the agent's own questions stay in its log | A `Decide` tab lists every open point with a suggestion and its reason |
| Drift | The spec says one thing and the mockup shows another | A badge on each control opens its card in the same file |
| Silent guesses | The agent fills a gap and the guess reads like a decision | The cell stays empty and the guess shows as a labelled ***suggestion*** |
| Reviewers cannot say yes | They can rewrite a spec but not approve a part | They comment, answer, and mark a function `Looks right` |
| Answers stay in comments | The answer is a comment, so the spec still says the old thing and the next agent run never sees it | The answer merges into the spec by id and the page rebuilds. A few lines of ***review text*** carry it |
| Nothing to test | A developer gets prose and has to turn it into tests alone | Each function has ***acceptance criteria*** with an id and a test level, and the `Test` tab shows where each one runs |

## Three things that should not drift apart

{{< diagram "meerkat-drift" "Top row, the usual way. Bottom row, Meerkat. Every dotted line is a place where the two sides can disagree and nobody finds out." >}}

| Thing | Used to live in | Now lives in |
|---|---|---|
| Screen | A mockup in another tool, with lookalike parts | The real components of a design system, inside the page |
| Spec | A document in another tool | Four layers in the same file |
| Decisions | Chat threads, document notes and the agent's log | The `Decide` tab, and a review text keyed by stable id |

A ***screen spec*** is the requirements for one screen, and in Meerkat it sits beside the screen it describes. ==A fact that lives in two places will be edited in only one of them.==

## Click a number, land on its spec

**Every function on the screen has a number, and one click takes a reviewer from the control to its spec.** A badge sits beside each control. A click opens that function's card and outlines the control and the card for a moment. The card holds the function's priority, roles, data, interaction and acceptance criteria, so nobody hunts through a document.

A dot on the badge means a decision is still open. The reviewer answers it on the card, or marks the function `Looks right`. ==Navigation and review are never this easy, because every function is one numbered click from its spec.==

An agent can walk the numbers too. For each number it reads the criteria, runs only the checks that carry those ids, and saves one piece of evidence under the same id. ==The same numbers that guide a reviewer let an agent prove a change works in a way that is deterministic, efficient and performant.== The ids are fixed, so the walk should repeat the same way. I will talk more about it in an incoming post, Tests that people and agents will actually run.

{{< diagram "meerkat-page" "An example, not a screenshot. Click badge 2 and the card of function 2 opens in the spec panel. The dot on the badge says that function still has an open decision." >}}

The number goes further than the screen. In `rooms-2.1`, Rooms is the screen, 2 is the function and 1 is the criterion, so one number leads from the control to the test that proves it.

## Real components on a real design system

**The screen is built from a real design system, so what the reviewer clicks is close to what the team will ship.** A ***design system*** is a shared set of screen parts. Meerkat has one core and one ***adapter*** for each system. The public adapters are Material UI 9, Ant Design 6 and shadcn/ui, and a project can write its own.

A page carries its design system's code inside, which is why it is 1 to 2.5 MB and needs no network. A `State` select flips the screen between the states the prototype has, such as Default, Loading, Empty, No results and Load failed, so a designer can check the states a mockup usually skips.

{{< diagram "meerkat-architecture" "Read left to right. A project keeps its design system as it is. The adapter is the only part written for it, and the core is the same for every project." >}}

## Not locked to a layout

**A screen can be a wizard, a dashboard, a board, a calendar, a settings page or a conversation.** The layout is free. The page asks for three things only.

- `App()`, one function for the whole prototype.
- One `Menu_<id>` function for each screen. It is only a name, and no menu has to show.
- A number badge on each function, with a matching card in the spec.

The spec gives each function a type, such as list, create form, edit form, detail, chart or other, and only a list has a Columns table. You can name the layout, such as "Make it a three step wizard". If you do not, the agent picks it from the job of the screen and writes one reason in `plan.md` before any code.

![A three step laptop request wizard built with a private in house design system. It is one screen with no side menu and no table, and the steps run down the left of the form. The functions bar names the three steps, and one decision waits under Needs you in the Decide tab.](/images/meerkat-wizard-page.png)

The page above is a three step laptop request, one screen with no menu and no table. The top bar shows no screen switch, because it appears only with two or more screens. The wizard is the only one of these layouts tested so far.

## Add an adapter for your own design system

**Your agent does the work.** You give one request, look at one test page, and then use it. You do this once for each design system, and the design system must be in React.

1. **Ask your agent.** Install the skill, open the project that uses your design system, and give it this text, with the parts in angle brackets changed.

```text {title="one request to the agent"}
Make a Meerkat adapter for our design system.
- Where it is: <an npm package such as @acme/ui, or the path of its source code>
- Our theme: <the path of the theme file, or "find it">
- Name the adapter: <acme>
- Is it private? <yes or no>
When it works, make a small test page with it and give me the path.
```

2. **Look at the test page** next to your real product. Compare the colours, the font, the buttons and the fields, and tell the agent what looks wrong.
3. **Use it.** Say "Make a Meerkat prototype with the acme adapter from this requirement".

The agent reads the project first and asks only what the project does not say. It writes the files, builds them, runs the design check, and plays a flow on a small test page. Then it reports what is in, what it left out and what it did not check.

What to expect for each case.

- Material UI, Ant Design or shadcn/ui with your own colours and fonts. It copies that adapter and changes the theme. This is the quick one.
- Your own React components in an npm package. It makes a new adapter. For a private package, log in to your registry first.
- Your own React components as source code. It packs the code, or writes a build script.
- A Figma file and no React code. Not possible. It offers the closest adapter with your colours.
- The design system changes. Say "Our design system changed. Update the acme adapter and our prototypes". A page keeps its old components until the agent builds it again.

## Four layers of spec

**One fact lives in one layer, so nothing is typed twice and nothing goes stale.** Priority is the example. If the screen and each of its functions both hold a priority, someone types it twice and the two can disagree. In Meerkat only the function holds it, and code works out the screen's.

| Layer | Answers | Holds |
|---|---|---|
| Product | Why, and for whom | Problem, roles, goals and non goals, success metrics, key tasks, quality, change log |
| Screen | Where, and in which state | Purpose, who can open it, screen states, status flow |
| Function | What one numbered part does | Priority, who can do it, which data, components, interaction, fields |
| Criteria | How we know it works | Given/When/Then lines with stable ids |

Code builds every summary, such as the table of screens or the role check, and a person never types one. Each part of the spec has two names. The heading is for people. A hidden label such as `data-part="goals"` is for scripts and the agent, so a person can rename a heading and nothing breaks.

Each criterion is one line in the ***Given/When/Then*** form, the same keywords that Gherkin uses ([Gherkin reference](https://cucumber.io/docs/gherkin/reference/)). It is a line of text in the page, not a `.feature` file, and Meerkat does not run Cucumber. The id is never renumbered or reused, and it holds the screen, the function and a counter. Each criterion also gets a test level. `story` is an interaction test on one screen, `e2e` is a test in a real browser, and `manual` is a person.

```html {title="one criterion, one id"}
<li data-edit data-ac="rooms-2.1" data-path="happy">Given the dialog has valid values, when the user clicks Confirm booking, then the dialog closes and a message says "Booked", with the room, the date and the times.</li>
```

## Decide tab and review text

**The agent never decides for the people. It suggests, says why, and waits.** Who can do what, which data a role sees, a status flow, a formula and any guessed rule stay empty in the spec. The agent puts its best value in `data-suggest` and its source in `data-basis`.

```html {title="a suggestion is a guess with a reason"}
<li data-edit data-ac="rooms-1.8" data-path="happy" data-suggest="Given the rooms load, when the screen opens, then the rooms are sorted by floor, then by name." data-basis="The prototype does this. The requirement names no order"></li>
```

The `Decide` tab lists every open point with the suggestion, the basis, and the buttons Accept, Change and Ask. An agent that asks twelve questions in a log has asked nobody. A question in this tab has at least been put to someone.

![The Decide tab of the room booking demo. The prototype is on the left, with a number on each control, and on the right seven decisions wait under a Needs you heading. Where the agent has a guess, it shows the suggestion and the reason for it.](/images/meerkat-room-booking-decide.png)

The page above is the public room booking demo, with made up data. An orange mark shows what needs a person, on the decisions, the function cards and the badges.

{{< diagram "meerkat-loop" "Follow the numbers. The loop closes at 6, where the merge writes into the same source the agent wrote at 1." >}}

When a person is done, Share copies a short review text. Each line is one action. `merge-review.js` applies it to the spec source by stable id and builds the page again. An id that no longer exists is reported and never dropped quietly.

```text {title="a review text, one line for each action"}
MEERKAT REVIEW 3
module: Orders admin
by: Ana
---
accept  orders.f1.who
answer  orders.f2.q1 :: No, one draft per date
comment orders.f2 [question] :: Is the reference shown on the invoice?
ok      orders.f1
```

The verbs are `accept`, `set`, `answer`, `comment`, `ok`, `section` and `resolve`. The edited file can still go back as a second route, but the text is a few lines instead of 2 MB, and it keeps working when the structure of the spec changes.

## Build and checks

**The agent edits two small files, and a script builds the page.** `src/proto.tsx` is the screen, `src/spec.html` is the spec, and `assemble.js` builds `index.html` from them. The agent never edits the built page by hand.

Scripts check what code can decide. Every function has a badge and every badge has a function, no text is cut off, no placeholder such as "Lorem" is left, every list has an empty state, and the flow of each criterion plays in a browser. A person looks at the rest, because taste is outside the checks.

## Where it fits, and why it exists

Meerkat fits when the screen should use your own design system, each function needs its own checkable spec, and the result should be one offline file. It gives the most value to one person who works on features with agents. If the team needs live comments from many people, a hosted tool does that better, and for one field on one screen a sentence in the ticket is less to run. Today it is checked in Chromium and works with React design systems.

Another reason for building it was to make the work around a requirement more agentic. Writing the PRD, building the prototype, analysing the requirement and checking the design usually sit in separate tools, and a person does each one by hand. Meerkat holds them in one file. The agent does the first pass with checks it can run, and a person reviews and decides.

It pays off most when a requirement is about to go to a coding agent and a wrong guess means a rebuild. Inside [Zoocraft](/zoocraft/), Meerkat runs before the build starts, and the page is the thing a person signs off.

## What to take from it

**Put the open questions in the thing people review.** ==A question in a log is a question nobody asked.== The page was never missing answers. It was missing a place where the questions could be seen.

**Let code build every summary.** ==Anything a script can roll up should not be typed twice.== A priority typed on a screen and again on its functions drifts apart.

**A guess needs a visible reason.** ==A guess with a reason is a question, and a guess without one is a decision somebody else made.== That is why the agent offers a value and a basis and leaves the cell empty.

## Try it

The source is on GitHub at [AlexSun98/meerkat](https://github.com/AlexSun98/meerkat). This is the install from the root of that folder.

```powershell {title="install and first run"}
# copy the skill into the user skills folder
Copy-Item -Recurse .\src $HOME\.claude\skills\meerkat

# then ask for it by name, with an adapter
#   Use Meerkat with the mui adapter: <paste the requirement>
```

Then four things to try, in order. The design check drives Microsoft Edge on Windows.

1. Run the request above on a short requirement and open `index.html`.
2. Open the `Decide` tab and answer one point, then press Share.
3. Paste the review text into the chat, and check that the agent merges it with `merge-review.js` and does not rebuild the prototype.
4. Switch the `State` select to Empty and look at the list.

## Glossary

Hover a marked term anywhere above to see its meaning. Click it to land here.

| Term | Meaning |
|---|---|
| acceptance criteria | Short testable lines that say how to know a function works. In Meerkat each is one Given/When/Then line with an id |
| adapter | The part of Meerkat that holds one design system, with its code, its starting page and a list of its components |
| agent skill | A folder of instructions and scripts that a coding agent such as Claude Code loads when a request matches |
| design system | A shared set of screen parts and rules, such as Material UI, Ant Design or shadcn/ui |
| Given/When/Then | A way to write a rule as a starting state, an action and a result. Gherkin uses the same keywords |
| Meerkat | An agent skill that builds one offline page with a clickable prototype, its spec and the open decisions |
| number badge | A small numbered button beside a control in the prototype. A click opens that function's card in the spec |
| review text | A short block of lines, one for each action a reviewer took, that goes back to the agent to merge by id |
| screen spec | The requirements for one screen. It says what the screen is for and what each function does |
| suggestion | A value the agent offers for a cell it must not decide, shown with its basis, and waiting for a person |

## References

- [Gherkin reference](https://cucumber.io/docs/gherkin/reference/), for the Given, When and Then step keywords. Checked on 15 December 2026.
