---
name: tech-post
description: The template and reading rules for a technical blog post about a tool, a library or an architecture. Starts from the reader's pain and is written for a tired reader. The write-post skill calls this when the post is a technical explainer, a "101", a tool review or an architecture write up. Can also be used alone for a quick draft.
---

# Write a technical post

A technical post has one job. A tired engineer opens it at 4pm, and ten minutes
later knows what problem the thing solves, whether it is their problem, and what
to do next.

Everything here serves that. The template is in `template.md`. Read it before
you write anything.

## The order of work

1. **Find the pain first.** Before any outline, answer the five questions in
   "The pain sheet" below. If the sources cannot answer them, the post is not
   ready and no amount of architecture detail will save it.
2. **Check the facts at the source.** Read the project's own README and docs.
   A model answer, a chat summary or a news article is a lead, not a fact.
   Every command, flag, name and number in the post comes from a page you
   opened. Keep a plain list of those pages for the References section.
3. **Draft into the template.** First read `content/posts/herdr-101.md` and the
   partials in `layouts/partials/diagrams/`. `CLAUDE.md` makes the Herdr 101
   shape and the map style diagrams a rule for every technical post. Write to `drafts/<slug>/04-draft.md`. Fill every
   section. If a section has nothing true to say, cut the section. Do not pad.
4. **Run the review list** at the end of this file, on your own draft, and fix
   what it finds.
5. **Hand back to write-post** for the question batch, the checks and
   publishing. Give the date a time and an offset, for example `2026-12-04T09:00:00+11:00`. A bare
   date is midnight UTC, and Hugo skips a post dated in the future.

## The pain sheet

Write the answers into `drafts/<slug>/02-outline.md`.

- **Who hurts?** One role, doing one task. "A developer running five coding
  agents", not "teams".
- **When does it hurt?** The moment. What is on the screen when it goes wrong.
- **What does it cost?** Time, money, a lost afternoon, a bad review. One real
  number or one real consequence.
- **What do people do today?** The workaround everyone already uses.
- **Why is that not enough?** The exact point where the workaround fails.

The opening paragraph and the section called "The problem" are written from
this sheet and from nothing else. The tool does not appear until the pain is on
the page.

## Rules for a tired reader

These decide the shape of every sentence. They set the reading level. They are
never printed in the post, and the post never says who it is for.

- **The answer is in the first hundred words.** A reader who stops there still
  leaves with what the thing does and who needs it.
- **Each section opens with its conclusion.** Evidence comes after. Nobody
  should have to read to the end of a section to learn its point.
- **Headings are the key term or the point.** When a section is about a named
  thing, the heading is the name: "Daemon", "Protocols", "Space, Tab, Pane".
  Otherwise the heading says the point, "It stops when the core stops", never
  "Limitations". The table of contents should read as the list of things a
  reader would search for.
- **Highlight the key terms** with the term token. See "The term token" below.
- **Every pain point goes in one table** in the problem section. One row per
  pain, what it looks like, and what the tool does about it. That table is the
  map of the post.
- **One idea per paragraph, three sentences at most.**
- **One table or one figure per section, not both.** A table has five rows and
  four columns at most. A bigger table is two tables or a paragraph.
- **Every new term gets one plain line the first time.** Daemon, PTY, escape
  sequence. Assume the reader knows a terminal and nothing else.
- **No forward references.** Do not write "more on this later". Say it now or
  say it there.
- **Numbers over adjectives.** "Starts in two seconds" or nothing. Never
  "fast".
- **Each mechanism is tied to a pain.** If a feature removes no pain from the
  pain sheet, it does not go in the post.
- **Length.** 1,000 to 1,500 words. Past that, cut the weakest section.

## The term token

A design rule for the whole site. A technical term or a piece of jargon gets
one visual treatment, the term token. It is mono type with a lime marker stripe
under it, defined in `assets/css/post.css`.

Write it in markdown as three asterisks each side.

```
***daemon***    ***OSC 7501***    ***JSON-RPC 2.0***
```

There are four inline styles and each has one job.

| Style | Markdown | Used for |
|---|---|---|
| Term token | `***term***` | A named concept, protocol, product or piece of jargon. Daemon, OSC 7501, tmux, Space, Pane |
| Code chip | `` `text` `` | Anything the reader types or sees on screen. Commands, flags, paths, state values, key presses |
| Bold | `**text**` | A label, in a table cell or at the start of a list item, that is not a term |
| Key line | `==sentence==` | The sentence that carries a section's argument. Red marker pen wash |

### The key line

A reader who reads only the underlined sentences should get the whole argument
of the post.

- **One per section at most**, and a section may have none. The takeaways
  section is the exception, with one per takeaway. Ten in a post is the
  ceiling.
- **A whole sentence, or two that make one point.** Never a phrase, never a
  heading, never a table cell.
- **It states a claim or a conclusion.** A fact from the docs, a command or a
  definition is not a key line.
- **Read them in order as a test.** If they do not add up to the argument, the
  wrong sentences are marked.
- A term token does not go inside a key line. A code chip may.
- `==text==` needs the goldmark `mark` extension, switched on in `hugo.toml`.
  The style is `.md mark` in `assets/css/post.css`.

Rules.

- **Once per term per post**, at the place the term is introduced or defined.
  After that it is plain text. A page striped in lime highlights nothing.
- **The token marks the name, and a plain line explains it** in the same
  sentence or the next. A token with no explanation is decoration.
- **Not in headings and not in References.** The TL;DR table may carry tokens,
  because the glossary tip explains them on hover.
- **A table that defines terms tokens its label column.** The Space, Tab, Pane
  table is the model.
- **A command is a token once, where it is named, and a code chip everywhere
  it is typed.** "A CLI called ***hc***" is a token. `hc run --bg` is a chip.
- **Three tokens in one paragraph is the ceiling.** More than that means the
  paragraph is a table.
- **Never tokens for emphasis.** Not for "important", "key" or "note".

### Every token has a glossary row

A post that uses tokens ends with a `## Glossary` section, placed just before
References. It holds one line of how to use it and one table.

```
| Term | Meaning |
|---|---|
| daemon | A program that runs in the background with no window of its own |
```

- The term cell matches the token text exactly, apart from case.
- One row per token, in alphabetical order. One plain sentence each, two at
  most. Product names say whose product it is.
- `static/js/glossary.js` does the rest. A token with a row gets a dotted line,
  shows its meaning on hover or focus, and jumps to its row on click. This is
  the same behaviour as the Zoocraft map.
- A token with no row gets no tip, which is a bug in the post. Check that the
  count of tokens equals the count of tokens with a tip.

## Geek density

Show the thing. A reader who builds software trusts a command, a diagram or a
table before a paragraph about them.

- **Every section carries an artefact.** A code block, a diagram, a
  table or an exact name from the docs. A section of prose alone is a section
  to cut or to rebuild.
- **Draw the architecture as a diagram, not as ASCII.** A diagram is an SVG
  partial in `layouts/partials/diagrams/<name>.html`, placed with
  `{{< diagram "<name>" "caption" >}}`. The look follows the Zoocraft map: a
  dotted grid stage, rounded boxes filled by role, a dotted line for a link
  that can be cut, and a legend band under the drawing. Reuse the classes in
  `.diagram` in `assets/css/post.css`. The caption tells the reader what to
  look at. Check it at 1440px wide, where it must fit with no scroll.
- **A code block is for code.** Commands, scripts, config and screen output go
  in a fenced block with a language, `bash` or `powershell`. A drawing never
  goes in a code block, and a command never goes in a diagram. Steps the
  reader will type are one block with `#` comments, not a numbered list.
- **A code block is a window with a title.** The render hook in
  `layouts/_default/_markup/render-codeblock.html` draws every fence as a
  terminal window with a copy button. Name the window after what the reader
  is doing, `` ```bash {title="run it and come back"} ``, not after the
  language. A block with no title shows the language.
- **Real identifiers.** Flags, file paths, state names, protocol numbers. `hc
  run --bg`, `~/.config/herdr-app`, OSC 7501. Never "a simple command".
- **A list of limits is a table.** One row per catch, the detail beside it. The
  "five rows" cap does not apply to that table. Eight honest rows beat five
  tidy ones.
- **Comment the code block, not the paragraph after it.** A short `#` note on a
  line saves a sentence.
- **No empty sentences.** Cut any sentence that could sit in a post about a
  different tool. "It is worth noting", "in the world of", "plays a key role",
  "takes this a step further", "at its core". If the sentence names nothing
  from this tool, it goes.
- **No warm up.** A section starts on its first fact. No line that says what
  the section is about to say.

How the LoopForge article does this, and it is the part worth copying. Each
feature gets a bold claim, the mechanism in two sentences with the real
directory or flag named, one figure, and a line that tells the reader what to
look at in the figure. Each case names its cost. The getting started block is
real commands with comments, then a numbered list of what to do next.

## Serious engineering, and funny

Both, in the same post. The engineering is serious and the tone is not solemn.

Serious means the post earns trust the way a design review does.

- Every mechanism comes with its failure mode. What happens when it stops,
  restarts, loses the network or meets a program that does not cooperate.
- Every choice comes with its trade. What the authors gave up to get it.
- Claims are sized to the evidence. "Herdr says" and "one review reports" are
  different sentences from "it does".
- What is not measured gets said out loud. A missing benchmark is a finding.

Funny means Alex's kind of funny, which is dry and comes from deflation. Make
the claim, then let the air out of it in the same breath. From the site:
"flat white, and I am fussy about it", "my knees now get a vote", "weekend
loops, no lycra ambitions".

- The joke is a short sentence after a true one. "An agent has no way to
  cough." "It is crash proof with an asterisk."
- One dry line per section is plenty. Two in a row is a routine.
- A joke never carries a fact and never replaces one. Delete every joke and the
  post must still be complete and correct.
- Aim it at the situation, the pitch or the industry. Never at a named person,
  and never at the reader.
- No exclamation marks, no puns in headings, no memes, no "spoiler alert".
- A joke that needs Alex to have done something he did not do is an invented
  claim. Cut it.
- If a line would not make a tired engineer breathe out through the nose,
  cut it. A flat joke costs more than no joke.

## Voice

`.claude/skills/write-post/voice.md` still holds the voice rules and the banned
word list, and they apply here. The short form:

- Short declarative sentences in plain words. Australian spelling.
- No em dash and no section sign. In post body text, no colons and no hyphens
  either, outside code, links and proper names.
- No "not X but Y" turns, no three part lists built to sound complete, no
  closing line that restates the headings.
- First person only for things Alex did. If he has not run the tool, the post
  says so once, plainly, and reports what the docs say. Never invent a test, a
  result or an opinion for him.
- Credit other people's findings by name in the sentence that uses them.

The repo's `humanizer` skill is a good last pass when a draft still sounds
machine made.

## Review list

Run this on the finished draft. Fix, then run it again once.

Pain:

- Does the opening describe a moment the reader has been in, with no product
  name in the first two sentences?
- Is there one real cost in "The problem"?
- Can every mechanism in "How it works" be traced to a line on the pain sheet?

Tired reader:

- Read only the first hundred words. Do you know what it does and who needs it?
- Read only the headings. Do they carry the argument?
- Is any paragraph over three sentences?
- Does every section have an artefact, and could any paragraph be a table?
- Is any term used before it is explained?

Truth:

- Was every command, flag and number seen on a primary page?
- Does the post say what the thing costs and where it breaks, in its own
  section?
- Does every mechanism name its failure mode and its trade?
- Does any "I" sentence describe something Alex did not do?
- Do two sources disagree anywhere? Then the post says which one it follows.

Voice:

- Search for the em dash, the section sign, and colons and hyphens in body
  text.
- Search for the banned words in `voice.md`.
- Does each section have at most one dry line, and does the post still stand
  with all of them removed?
- Is the same sentence used twice? The source article this template came from
  repeats its one line summary three times. Say it once.

## How this fits with write-post

`write-post` is the entry point for every post on this site. For a technical
post it uses this skill for the pain sheet, the template, the rules above and
the review list. It keeps the parts this skill does not have: the tagged source
file, the claims ledger, one batch of three questions after the draft, and one
fresh checker with a disclosure gate. The pre-commit hook looks for the ledger
and the checker's findings, so a post drafted here still goes through those two
steps before it is committed.
