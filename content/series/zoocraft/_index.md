---
title: "Zoocraft"
fullTitle: "Zoocraft: notes from building a software factory"
subtitle: "Notes from building a software factory"
weight: 3
status: "planning"
accent: "var(--lime)"
plannedChapters: 15
# Not ready to read. The series stays on the shelf as a closed book: no page of
# its own, no chapter pages, and no chapter in any list, feed or sitemap. The
# map page greys out its "Read the series" button on the same flag. To open the
# series, delete `planning`, both `build` blocks below, and set the status.
planning: true
# Pinned on the home page. With no series page to open, the pinned card goes
# to the map instead.
pinned: true
planningLink: "/zoocraft/"
build:
  render: never
cascade:
  - build:
      render: never
      list: never
    target:
      kind: page
description: "A ticket goes in and a pull request comes out. Why I built it, how each part works, the choices behind it, and what I learned along the way."
---
