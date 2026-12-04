---
name: write-post
description: Turn a Notion draft or research notes into a first-person post for this blog. Runs intake, an outline, a sourced draft, one short batch of questions, and a fresh-eyes check with a disclosure gate before publishing. Technical posts are drafted with the tech-post skill's template. Use when the user wants to write, draft or publish a blog post, or points at a Notion page or notes to turn into a post.
---

# Write a post

Research notes hold ideas. They do not hold experience. A model given notes and
asked for a first-person post will invent the first person, and this site
carries Alex's real name. So this skill mines the human for the personal
material and refuses to ship a first-person claim that nothing backs.

Six stages. Resumable. The draft comes first and the questions come after it,
in one short batch.

## Technical posts use the tech-post template

A post that explains a tool, a library or an architecture is drafted with
`.claude/skills/tech-post/`. Read its `SKILL.md` and `template.md` at Stage 2
and follow them for the pain sheet, the section order, the rules for a tired
reader and the review list. This skill still owns the workspace, the sourcing
rule, the single question batch, the checks and publishing.

A personal post or a series chapter does not use that template. It follows the
stages below as written.

## Invocation

- `/write-post <notion-url>` starts a new post from a Notion page.
- `/write-post <path>` starts from local notes.
- `/write-post <slug>` resumes an existing post.

If a `drafts/<slug>/` folder already exists, read `00-state.md` and continue
from the stage it names. Never restart a post that has interview answers in it.

## Posts and chapters

A post goes to `content/posts/`. A series chapter goes to
`content/series/<series>/`. Both run every stage in this file, unchanged.

If the work is a chapter, read `chapters.md` before Stage 4. A chapter has a
different shape from a post and a different place on disk, and drafting a
chapter with a post's arc is the failure that file exists to stop.

## Workspace

Everything in progress lives in `drafts/<slug>/`, which is gitignored.

```
00-state.md      current stage, decisions taken, what to do next
01-source.md     source material, every block tagged by origin
02-outline.md    thesis, claims, reader, gap map
03-interview.md  questions and verbatim answers, with line IDs
04-draft.md      the post
05-claims.md     claims ledger
06-checks.md     checker findings and disclosure decisions
```

Update `00-state.md` at the end of every stage. Alex will stop partway through
and come back days later.

## Stage 1: intake

Get the source material in, and tag where every piece came from.

Notion, in order of preference:

1. The Notion MCP tools, `API-post-search` then `API-retrieve-page-markdown`.
   Read only. Never write back to Notion.
2. A Notion markdown export that Alex saves into the drafts folder.
3. Paste into the chat.

If the MCP call returns 401, say so plainly and offer options 2 and 3 rather
than retrying.

Local research notes: read the paths Alex gives.

Then write `01-source.md`. Every block carries a tag:

- `[mine]` Alex's own thinking. Can become an "I" sentence later.
- `[research]` someone else's work. Carries a source URL. Never becomes an "I"
  sentence.
- `[unknown]` cannot tell.

Ask Alex about every `[unknown]` block before moving on. This tagging is what
stops a borrowed idea appearing in the post as something Alex did.

## Stage 2: outline and gap map

Read the source. Write `02-outline.md` with:

- The thesis, one sentence.
- The three to six claims that carry it.
- Who the reader is and what they already know.
- What the reader should do differently after reading.
- The gap map: for each claim, what it lacks.

Gap types: `no-story`, `no-number`, `no-failure`, `no-stakes`, `borrowed`.
Defined in `interview.md`.

Do not stop here for approval. Go on to the draft. The thesis and the gap map
go to Alex together with the draft, so he reacts to a post and not to a plan.

## Stage 3: draft

Read `voice.md`, then `01-source.md` and `02-outline.md`.

Write `04-draft.md`. The hard rule:

> Every sentence containing "I", "my", "me" or "we" must cite a `[mine]` source
> line or, after Stage 4, an interview line ID, recorded as a row in `05-claims.md`.

If a sentence needs a citation you do not have, do not write the sentence. Add
the gap to `00-state.md` and raise it.

Research claims get attribution in the text and an entry in a References
section at the end, matching the style of the existing posts.

Structure follows the site: a short opening that lands the stakes, H2 sections
that become the table of contents, code blocks only where the code is real, and
a closing section on what changed rather than a summary.

For a technical post, the draft is the tech-post template filled in.

## Stage 4: one batch of questions

Show Alex the draft, then ask. One message, three questions at most, taken from
the gap map. No one at a time interview and no second interview later.

Ask only what changes the post. Whether he ran the thing, what it replaced for
him, and whether a pasted block is his own writing are the usual three.

Record his answers verbatim in `03-interview.md` with line IDs, in the shape
`interview.md` shows. Work them into the draft and add the ledger rows. If he
does not answer a question, the post says plainly what is not known and moves
on. `interview.md` keeps the question banks. Its one question per message
stance no longer applies.

## Stage 5: checks

Spawn a fresh agent with no drafting context. Give it `checks.md`, the draft,
the ledger, the interview and the source. It runs three passes: sourcing, voice,
and the disclosure gate. Findings go to `06-checks.md`.

**Gate 2.** Walk Alex through every disclosure hit. He decides `keep`, `redact`
or `generalise` on each. Do not decide for him.

Publish stays blocked while any sourcing finding or any disclosure hit is open.

## Stage 6: fix, then publish

Fix what the checker found. Sections marked `GENERIC` or `ABSTRACT` get
tightened or cut. They do not start another interview. If a fix needs a fact
only Alex has, add it to one follow up message with the disclosure decisions,
and keep it to two questions.

Run the checks a second time after the fixes. Two rounds is the cap. If the
verdict is still `BLOCKED`, stop and report what is failing and what each round
tried. Never weaken a check to reach a clear verdict.

Once the verdict is `CLEAR`:

1. Write the post to `content/posts/<slug>.md`, or the chapter to
   `content/series/<series>/<NN-slug>.md` with the front matter in `chapters.md`.
   A post's front matter:

   ```yaml
   ---
   title: "Sentence case, no trailing period"
   date: YYYY-MM-DD
   tags: ["free form", "several"]
   categories: ["AI"]        # keep to AI, Engineering, Meta
   description: "One sentence for post cards and search results."
   pinned: true              # optional
   ---
   ```

2. Run `hugo --quiet`. It must build with no errors.
3. Draw the cover at `layouts/partials/covers/<slug>.html`. Read `cover.md` and
   work through it in order: name the idea in one sentence, list the objects the
   argument actually leans on, pick three to five, decide the relation between
   them, then draw to the house style and run the checks in that file. The
   procedural fallback works, so a cover is optional. A cover that illustrates
   the title instead of the claim is worse than no cover.
4. Commit on a branch named `post/<slug>`.

**Gate 3.** Ask Alex before opening a pull request. Never open one unprompted.
When he says yes, hand off to the `create-pr` skill, which owns the title
format, the body template and the squash merge.

## Rules that hold across every stage

- Never invent a first-person claim. Missing citation means the sentence does
  not get written.
- A sentence with no "I" in it can still be an invented claim. Sentences written
  to join two sections, or to tell the reader what the work contains, need a
  ledger row like any other. See `chapters.md`.
- Never blend `[research]` into an "I" sentence.
- Never report a stage complete with a gap still open. Say what is open.
- The cover argues the post's claim, not its title.
- No em dash, no section sign, anywhere.
- Notion is read only.
- The checker never edits. The drafter never grades its own work.
