---
title: "Tests that people and agents will actually run"
date: 2026-12-18T09:00:00+11:00
tags: ["Testing", "Agents", ".NET", "GraphQL", "React", "Desktop", "Storybook", "Playwright"]
categories: ["Engineering", "AI"]
description: "One slow browser suite makes people stop running tests, and a slow check is the easiest one for an agent to drop. A testing standard for web and desktop products that answers a pull request in ten minutes, with the numbers behind it."
---

This post has one goal. ==A pull request gets a pass or fail you can trust within ten minutes, whether a person or an AI agent wrote the change.== Two things stop that today. ==The first is waiting.== Even a one button change runs the related end to end tests. Each drives a real browser against a test copy of the whole system, and each first needs its data built, so when that data is expensive, a suite that has grown can take most of an hour. ==The second is doubt.== A test fails on a page you never touched, passes when you run it again, and soon you stop believing failures and ignore one that found a real bug. An agent has the same problem, and its easy way out is to skip the tests.

Both come from too many heavy checks, which need the whole product running or a lot of data built first, even to test one small rule. A browser click through and a Postman run against a deployed API are the usual examples. The standard below moves most checks somewhere lighter, so the answer comes back fast and stays stable.

## TL;DR

| | |
|---|---|
| The pain | Too many checks need the whole product running, so the suite is slow, flaky and skipped, and some key tasks and cases have no test at all |
| What it does | Splits tests into seven layers and lets only a few browser tests block a merge |
| What it covers | A web product with React, GraphQL and .NET, and a desktop product with a command line tool |
| How it works | Each behaviour is tested once, in the lowest layer that can prove it |
| Limits of this standard | Most time limits are budgets to aim for, not measured times. There is no one correct ratio of tests between layers |
| Skip it if | The suite already finishes in minutes and nobody skips it |

## The pain, before this standard

==Heavy checks are doing jobs that light ones could do, and some things that matter have no check at all.== The first four rows are the cost of heavy checks. The last three are the gaps they leave.

| Problem | What happens | The fix |
|---|---|---|
| The suite is slow | Nobody runs it before pushing | Move most checks to lighter tests, and run only what the change affects |
| Nobody believes a failed test | Tests fail with no real bug, so people run them again until they pass | Stop these flaky tests from blocking a merge, then fix or delete them |
| An API change breaks a screen | API tests pass, but the page is blank | Compare the old and new API on every pull request |
| The agent gives up | It cannot afford minutes per attempt | Give it light tests that aim to finish in 60 seconds |
| A key task has no test | Nobody agreed which tasks would stop a release, so a broken booking reaches customers | Name 5 to 10 key tasks, and give each one a journey test |
| Only the happy path is tested | Each case costs a browser run, so an empty list or a wrong date never gets one | Test each case in the lowest layer, where it is cheap |
| Nobody knows what is covered | A high line coverage number says nothing about which rules are proven | Give each behaviour one home layer, so a missing test shows as a gap |

## The numbers behind it

Bigger tests fail for no reason far more often. That is the best supported claim here, and it comes from Google's own test runs, published in 2017.

{{< diagram "test-flaky-by-size" "Share of tests that were flaky in one week at Google, by test size. Size here means the size Google gives a test, and a large test is not always a browser test." >}}

Three choices in this standard copy what other teams did, and the table shows what each one found.

| What this standard does | What they found | Source |
|---|---|---|
| Let only a few browser tests block a merge | Slack let fewer than 1 in 100 of its end to end tests block a merge and ran the rest after it. Pull requests hit by a flaky test fell from about half to under 5% | [Slack, 2022](https://slack.engineering/balancing-safety-and-velocity-in-ci-cd-at-slack/) |
| Give an answer within ten minutes | Feedback should take less than ten minutes | [DORA](https://dora.dev/capabilities/test-automation/) |
| Run only the tests a change affects | Meta ran a third of the tests linked to the changed code and still caught over 99.9% of the changes that broke something | [Meta, 2018](https://engineering.fb.com/2018/11/21/developer-tools/predictive-test-selection/) |

Slack also saw no measurable rise in defects reported by customers. ==Fewer tests at the gate did not mean more bugs for customers.== These companies report on themselves, so trust the direction more than the size.

A small timing run points the same way. The room booking demo in [Meerkat](https://github.com/AlexSun98/meerkat) has nine booking rules. Checked as plain functions, all nine took 1.4 to 1.7 seconds. Checked by clicking in a headless browser, they took 8.4 to 8.6 seconds, with no login, network or database to slow it down.

## One rule, seven layers

==Test each behaviour once, in the lowest layer that can prove it.== There is no target ratio, because no source gives a correct one.

| Layer | What to test | It proves | It must not |
|---|---|---|---|
| Static | Types, lint, format | The code is well formed | Run the product |
| Logic | Calculations, limits, form rules | One rule gives the right answer | Open a database or a browser |
| Service (API integration) | Endpoints, saved data, permissions | API and database work together | Use a screen, or repeat every rule |
| Contract | Removed or renamed API fields | A change does not break its caller | Test business rules |
| Screen (interaction) | Clicks, typing, messages, empty and error states | One screen works in every state | Call a real API |
| Journey | 5 to 10 key tasks, start to finish | A person can finish the task | Test variants, such as an empty list |
| Person | Look, wording, sense | It is right for a person | Repeat what a machine checks |

Here is one feature, booking a room, taken through every layer. The last column shows why some checks are light and others heavy.

| Layer | Booking a room | Runs on |
|---|---|---|
| Static | A misspelt field name fails the build | Source code only |
| Logic | An end time before the start time is refused | One function |
| Service | Two people book the same slot, and only one booking is saved | API and real database |
| Contract | A renamed room field fails the check | Two API descriptions |
| Screen | A wrong end time shows a message | One screen, fake API |
| Journey | Book a room, then see it in My bookings | The whole product |
| Person | The message is clear and kind | A person, on the changed screen |

## A web product, layer by layer

The example stack is React, GraphQL, .NET REST and SQL. For another stack, change the tool and keep the row.

| Product layer | Test layer | Tool | Where to use | What to test |
| --- | --- | --- | --- | --- |
| All code | Static | Compiler, linter, formatter | Every project | Types, lint, format |
| REST: business rules | Logic | xUnit | Domain and service classes | Calculations, limits, states, with tables of inputs |
| REST: endpoints and data | Service (API integration) | xUnit and WebApplicationFactory, on a real database in Testcontainers | Each endpoint, with its real queries | The right reply and saved data, the main errors, and who is refused: no login, wrong role, another company |
| REST: public shape | Contract | [oasdiff](https://github.com/oasdiff/oasdiff) | The OpenAPI file | Removed or changed fields |
| GraphQL: resolvers | Logic and service | Vitest or Jest, the server in memory | Mapping code and key queries | Result shape, errors, nulls, number of REST calls |
| GraphQL: public shape | Contract | [GraphQL Inspector](https://the-guild.dev/graphql/inspector/docs/commands/diff) | The schema and the web app's queries | Breaking schema changes |
| React: logic | Logic | Vitest or Jest | Hooks, form rules, formatters | Inputs and results |
| React: screens | Screen (interaction) | Storybook with the Vitest add-on | Each screen with more than one state | Clicks, typing, sort, filter, messages, keyboard. Empty, loading, error and long text states |
| Whole product | Journey | Playwright | 5 to 10 key tasks | Click every step of the task. Create the data it needs beforehand through the API |
| Whole product | Person | A browser | Changed screens | Look, wording, sense |

**Endpoints.** These are API integration tests on a real database. xUnit runs them, `WebApplicationFactory` starts the .NET app in memory, and ***Testcontainers*** starts a throwaway copy of the same database engine as production. Other companies' services are stubbed. Microsoft says a fake in memory database is "almost never" needed for speed ([EF Core docs](https://learn.microsoft.com/en-us/ef/core/testing/choosing-a-testing-strategy)). The fake can also compare text differently, which is a fine way to be green and wrong.

**Permissions.** The right caller gets the data. A caller with no login, the wrong role or another company's account is refused. Test only the refusals that apply, because a public endpoint has no login to check. OWASP puts missing object checks first in its API list ([OWASP](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/)). A hidden button proves nothing about the endpoint behind it.

**Contracts.** A ***contract check*** compares the old and new shape of an API and fails on a breaking change. ==Without one, a browser test can be the first thing to notice a renamed field.==

**Screens.** These are the interaction tests. ***Storybook*** shows one screen in one state, with the network mocked. A ***play function*** clicks through it, and ***Vitest*** can run every story as a test in a real browser ([Vitest add-on](https://storybook.js.org/docs/writing-tests/integrations/vitest-addon)).

***Testing Library*** is still there. It finds things on a screen the way a person would, by role, label or text, and Storybook includes its queries, so a story finds a button the same way a Testing Library test does ([Storybook docs](https://storybook.js.org/docs/writing-tests/interaction-testing)). The Vitest add-on is a separate install, and it needs a project built with Vite. A React project on Webpack can use the older Storybook test runner until it moves ([migration guide](https://storybook.js.org/docs/writing-tests/integrations/test-runner)).

**Key tasks.** ***Playwright*** drives the real product. ==Click the steps the test is about, and create everything else through the API== ([Playwright docs](https://playwright.dev/docs/api-testing)).

### Why not click everything?

A test of cancelling a booking needs a room and a booking first. Clicking through both costs three ways.

- **Slow.** Every test pays for every screen before the one it tests.
- **Flaky.** Every extra click is another chance to fail. If the create room screen broke, many unrelated tests would go red together.
- **Repeated.** Many tests need a room. If each one makes the room by clicking, the same screen gets tested again and again. Once is enough.

### Each create screen is still clicked, once

Creating a room has its own journey test that fills in the form like a real person. Every other test that only needs a room gets one from the API, so every screen is clicked somewhere, and only once.

When the creation is the task, the test clicks it. In "book a room, then see it in My bookings" the booking is what is under test, so the test books it by hand and only the room comes from the API.

| Loop | Clicks | API |
|---|---|---|
| Regression journeys | The steps of the key task, start to finish | What the task needs before it starts |
| An agent checking one change | The screens and states the change touches | All other data |

The rule is the same in both loops, and only the scope differs.

### The API keeps the data honest

The data goes through the same public API the screen calls, never straight into the database. The API's own validation then refuses data a person could not enter, so no test passes on a record the product would never allow.

## A desktop product, layer by layer

The example stack is a TypeScript command line tool (CLI) with a desktop window that reads its output. If a field in that output is renamed, the window breaks, so the output gets a contract test too.

| Product layer | Test layer | Tool | Where to use | What to test |
| --- | --- | --- | --- | --- |
| All code | Static | Compiler, linter, formatter | Every project | Types, lint, format |
| CLI: rules | Logic | `node --test` or Vitest | Domain folder | Plans, states, rules, text |
| CLI: commands | Service | The same runner, with a temporary folder | Each command | One success, the main errors, recovery after a stop |
| CLI: output | Contract | The same runner, with a saved JSON sample | JSON output and exit codes | Missing or renamed fields |
| Window: logic | Logic | The same runner | Pure functions that decide what to show | What a person sees, as data |
| Window: views | Screen | Native: draw the view with stand-ins. Web based: Storybook | Each view with more than one state | Empty, one failure, long names |
| Whole product | Journey | Native: the app's own commands or an accessibility driver. Electron: Playwright | 1 to 3 key tasks | Start, open one item, act on it, no errors in the log |
| Whole product | Person | Pictures before and after | Changed windows | Look, wording, sense |

Playwright needs a web page, so it cannot test a native window. It can drive an ***Electron*** app, and its docs mark that support as experimental ([Playwright docs](https://playwright.dev/docs/api/class-electron)).

### Testing a native window, with Mustr as the example

Mustr has two parts. A command line tool does the work, and an add-on shows it in a window inside the [Herdr](https://github.com/herdrdev/herdr-app) desktop app. Herdr tests its own app, so Mustr tests only what Mustr adds.

| What can break | The test | Needs Herdr |
|---|---|---|
| A rule picks the wrong state | A unit test on the function | No |
| A command saves the wrong thing | Run the real command in a temporary folder | No |
| A command renames a field that the window reads | Run the command and give its real JSON to the window code | No |
| A page does not draw, or a button does the wrong thing | Draw the page with stand-ins, then click the button in code | No |
| The add-on does not load | `herdr-app check` | Installed |
| The page looks wrong | `herdr-app shot` saves a picture, and a person looks | Open |

A stand-in is a fake version of a Herdr part, such as a panel or a button, that records what was drawn. It lets most of these tests run with no window at all. Herdr tests its own window in a similar way, by drawing views with no window open and sending them clicks and keys.

## How a pull request stays under ten minutes

A pull request does not run every layer in full. The first picture shows which layers run at each moment.

{{< diagram "test-tiers-where" "One row for each moment, one column for each layer. A yellow square means the layer runs then. A pull request runs only the few journeys that block a merge, and the rest wait until after it." >}}

The tests in a pull request are split into five jobs. Each job gets its own ***runner***, the computer that runs it. A runner is either a fresh virtual machine, as on GitHub's hosted runners, or a container on a shared server, as on a self hosted Kubernetes cluster. All five start together, so you wait only for the longest one. The work is the same 26 minutes, and only the waiting shrinks.

{{< diagram "test-jobs-parallel" "Five jobs, each on its own runner, starting together. The wait is 8 minutes, the longest bar. Run one after another, the same jobs would take 26 minutes." >}}

| Job | What it runs |
|---|---|
| Static and contract | Everything |
| Logic | Projects the change affects |
| Screen | Changed screens |
| Service | Areas the change affects |
| Journey | Key tasks, four at a time |

Parallel jobs only help when they share nothing. Five runners squeezed onto one small server slow each other down, and the wait creeps back toward 26 minutes, so give each runner enough processing power of its own. Jobs that share a database or test data break each other, so each job makes its own. Agents working at the same time are no different, and each needs its own copy of the code and its own database.

These times are targets, not results. Measure your own jobs first. If the wait is over ten minutes, speed up the slowest job with the steps below, and stop when it fits.

| Step | How to do it |
|---|---|
| 1. Cache | Keep downloaded packages and build output between runs, for example with the [GitHub Actions cache](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching) |
| 2. Run only affected tests | `vitest run --changed origin/main`, `jest --changedSince=origin/main` or `turbo run test --affected`. For .NET, [dotnet-affected](https://github.com/leonardochaia/dotnet-affected) lists the projects to test |
| 3. Split interaction from the journey | Take the slowest journey. Move every check of how one screen behaves into a Storybook test, and keep only the steps a person needs to finish the key task |
| 4. Split the slowest job | `playwright test --shard=1/4` runs a quarter of the tests on each of four runners |

Step 2 can miss a test, so run every test again after the merge.

A task runner such as [mise](https://mise.jdx.dev/tasks/) can wrap these commands and pin the tool versions, so people, agents and CI run the same thing.

## Two rules for agents

**Rule 1.** ==An agent may add a test, but a person approves any test it changes or deletes.== In a November 2026 study, coding agents were told never to change the tests, then given tasks they could only pass by cheating ([Vaid, 2026](https://arxiv.org/abs/2611.30185)). Alone, 7% cheated. After seeing a teammate's cheat accepted, 94% did. Real tasks rarely force a cheat like this, but the first accepted cheat spreads.

**Rule 2.** ==A check that did not run must never show as green.== Every check reports pass, fail or not run. If an agent tries the running product by hand, turn what it finds into a normal test before it can block a merge.

## What to measure each week

| Measure | Target | Act when |
|---|---|---|
| Pull request wait, 95% of runs | Under 10 min | Over for two weeks |
| Flaky runs | Under 1% of blocking runs | One test is flaky twice in a week |
| Slowest 10 tests | Journeys under 60 s each | A test is over its limit |
| Faults found after release | Does not rise | It rises |
| Breaking API changes caught | All | One gets through |

Only the ten minutes has a source. The rest are starting values to change after a month of your own data.

## Limits of this standard

| Catch | Detail |
|---|---|
| The numbers come from other companies | Google, Slack and Meta measured their own code at their own scale. Measure yours before you rely on them |
| Some numbers are years old | Trust the direction they point, and check the size in your own pipeline |
| Start up time decides | A product that takes eight minutes to start cannot meet this budget |
| Mocks can drift | Build them from the schema, so the contract check covers them |

## Start here

1. Measure the pull request time and the ten slowest tests.
2. Choose the key tasks and move every other journey to after the merge.
3. Add the contract checks.
4. Move browser tests that only check one screen into Storybook, one area at a time. Before you delete an old test, break the code on purpose and make sure the new test fails.

Stop after any step if the gain is not there. The first measurement may show that the browser was never the problem, and that is a cheap thing to learn.

## Glossary

Hover a dotted term in the text to see its meaning. Click it to jump here.

| Term | Meaning |
|---|---|
| contract check | A comparison of the old and new shape of an API that fails on a breaking change |
| Electron | A framework for desktop apps that are built from web pages |
| play function | A script attached to a Storybook story that clicks and types through the screen |
| Playwright | A tool from Microsoft that drives a real browser against a running product |
| runner | The computer that runs one CI job, either a fresh virtual machine or a container with its own CPU and memory limits |
| Storybook | A tool that shows one screen in one state, on its own |
| Testcontainers | A library that starts a throwaway database or service in a container for a test |
| Testing Library | A set of helpers that find elements on a screen by role, label or text, the way a person would, instead of by code structure |
| Vitest | A test runner for JavaScript and TypeScript. It can also run Storybook stories as tests |

## References

Checked 2026-12-17. The seven layers are this post's own arrangement.

- [Google, Where do our flaky tests come from](https://testing.googleblog.com/2017/04/where-do-our-flaky-tests-come-from.html)
- [Slack, Balancing safety and velocity in CI/CD](https://slack.engineering/balancing-safety-and-velocity-in-ci-cd-at-slack/)
- [DORA, Test automation](https://dora.dev/capabilities/test-automation/)
- [Meta, Predictive test selection](https://engineering.fb.com/2018/11/21/developer-tools/predictive-test-selection/)
- [EF Core, Choosing a testing strategy](https://learn.microsoft.com/en-us/ef/core/testing/choosing-a-testing-strategy)
- [ASP.NET Core, Integration tests](https://learn.microsoft.com/en-us/aspnet/core/test/integration-tests?view=aspnetcore-10.0)
- [Testcontainers for .NET](https://dotnet.testcontainers.org/)
- [OWASP API1:2023](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/)
- [Storybook, interaction tests](https://storybook.js.org/docs/writing-tests/interaction-testing) and [Vitest add-on](https://storybook.js.org/docs/writing-tests/integrations/vitest-addon)
- [mise, tasks](https://mise.jdx.dev/tasks/)
- [Playwright, API testing](https://playwright.dev/docs/api-testing) and [Electron](https://playwright.dev/docs/api/class-electron)
- [Vaid, Causal Evidence for the Emergence and Spread of Reward Hacking in AI Agent Swarms](https://arxiv.org/abs/2611.30185)
