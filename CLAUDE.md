# Working notes for this site

## Posts go through the write-post skill

Any new post, or any rewrite of an existing post, runs through
`.claude/skills/write-post/`. Do not freehand a post into `content/posts/`.

The reason is narrow. Research notes and outlines carry ideas, not experience.
A model asked for a first-person post without an interview will invent the
first person, and this site carries my real name. The skill exists to mine me
for the real material and to block any "I" sentence that nothing backs.

If `.claude/skills/write-post/` is missing from the working tree, stop and say
so. Do not write the post anyway.

That happens more often than it should. Skills are versioned content, so a
branch cut before the skill was committed does not have it. New worktrees
branch from `origin/main` by default, so any skill that has not reached `main`
is invisible inside them. Check for the folder before you start, not after.

## Technical posts copy the Herdr 101 shape

A post about a tool, a setup, an architecture or a comparison copies the shape
of `content/posts/herdr-101.md`. Copy the shape, never the wording. Read that
post and the partials in `layouts/partials/diagrams/` before the first draft.

- **Pain first.** The opening is a moment the reader has been in, with no
  product name in the first two sentences. A pain table comes before any
  mechanism: one row per pain, one column per option.
- **Solution second.** Every mechanism names the pain row it removes. A
  mechanism with no pain row is cut.
- **The shape.** Opening, TL;DR table, the pain, how it works with the diagram
  first, how it compares, where it was used, what it costs, what to take from
  it, try it, is it worth it, glossary, references. The template is
  `.claude/skills/tech-post/template.md`.
- **Diagrams in the map style.** Draw the architecture and the concept, never
  ASCII in a code block. Each diagram is a partial in
  `layouts/partials/diagrams/`, placed with the `diagram` shortcode, with the
  Zoocraft look: dotted grid stage, boxes filled by role, a dotted line for a
  link that can be cut, a dashed frame for what lives or dies together, and a
  legend band under the drawing. Reuse the `.diagram` classes in
  `assets/css/post.css`. An architecture post carries at least two, one for how
  the parts connect and one for what fails together. Check each at 1440px.
- **Mobile friendly.** A post must read well on a phone, and most readers
  open it there. Before a post is done, load it at 375px wide in the browser
  pane and check each point below. The page itself must never scroll sideways.
  - Tables hold three columns at most. A fourth column only works if every cell
    is a few words. On a phone a wide table scrolls inside its own box and the
    last column is hidden, so a pain table with four wordy columns fails. Split
    it or turn it into a list.
  - Keep cells short. A cell that wraps to eight lines at 330px is a paragraph.
  - A diagram scrolls inside its stage below 600px. Its text must stay at 9px
    or larger at that width, and nothing may clip. Keep labels short, and put
    the point in the caption and the text, never only in the drawing.
  - A code block holds lines short enough to read without sideways scroll, so
    break long commands with a comment line. Names of windows stay short.
  - Headings, key lines and the opening must work as plain text with no
    layout, since the table of contents is hidden on a phone.
  - Do not rely on hover. The glossary tip shows on hover, so a term must also
    be explained in the sentence that introduces it.
- **Terms.** Each term gets the term token once and a glossary row.
- **Facts.** Every command, flag and number comes from a page opened in this
  session. A chat summary is a lead, not a source.

## Post workspaces

Work in progress lives in `drafts/<slug>/`, which is gitignored. The claims
ledger (`05-claims.md`) and the checker findings (`06-checks.md`) are the proof
that the skill ran. A pre-commit hook refuses a post commit when they are
missing.

Enable the hook once per clone:

```
git config core.hooksPath .githooks
```

## Series

Long-form work lives in `content/series/<series-slug>/`, one file per chapter,
ordered by the zero padded `chapter` in the front matter. Not by `weight`:
Hugo's `ByWeight` treats `weight: 0` as unweighted and sorts it last, so chapter
00 ends up at the bottom. On the shelf, series sort pinned first and then by
`weight`. A series' own page is its table of contents and the
`/series/` page is the shelf. Layouts are in `layouts/series/`.

A chapter runs through the write-post skill exactly like a post does, and
`.claude/skills/write-post/chapters.md` covers what is different about drafting
one. The pre-commit hook guards `content/series/` as well as `content/posts/`,
and finds the drafts workspace through the `draftSlug` front matter key.

A chapter page is the same width and the same three column grid as a post.
`assets/css/series.css` adds the chapter tree, the sticky rail and the shelf, and
deliberately overrides no widths or type sizes from `post.css`. Keep it that
way: a reader moving between a post and a chapter should not cross a layout
boundary.

Cards in a list are all the same height, and that is held by fixing how many
lines each part gets, not by hoping the copy behaves. On the series shelf the
title and subtitle are one line, the description is always exactly two, clamped
when it runs long and padded when it runs short, and the jump row never wraps.
Apply the same rule to any new card: decide the line count, then clamp to it. A
row of cards at different heights reads as broken rather than as varied.

Body text in `.md` is justified with automatic hyphenation, set in `post.css`.
Hyphenation depends on `lang="en"` in `baseof.html`. Code blocks, tables and
headings stay ragged right, and justification switches off under 640px, where
the line is too short to justify without looking broken.

## Style

`.claude/skills/write-post/voice.md` holds the voice rules and the banned word
list. They apply to every markdown file here, not only to posts. No em dash and
no section sign anywhere.

## Git

Personal identity for this repo. No AI co-author trailer in commits. Push with
the `AlexSun98` GitHub account.
