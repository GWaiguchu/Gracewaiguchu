#!/usr/bin/env bash
set -euo pipefail

REPO_NW="Gracewaiguchu/Gracewaiguchu.github.io"
COMMIT_MSG="Initialize Eleventy site: add source, RSS, search, workflow, favicon, robots, styles"

# Helpers
err() { echo "ERROR: $*" >&2; exit 1; }

# Ensure we're in a git repo
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  err "Not inside a git repository. Run this from the local clone of ${REPO_NW}"
fi

# Check remote origin
ORIGIN_URL=$(git remote get-url origin 2>/dev/null || true)
if [[ -z "${ORIGIN_URL}" ]]; then
  err "No remote 'origin' configured. Set origin to https://github.com/${REPO_NW}.git and try again."
fi

if ! echo "$ORIGIN_URL" | grep -q "${REPO_NW}"; then
  echo "Warning: remote origin does not appear to be ${REPO_NW} (origin = ${ORIGIN_URL})."
  read -p "Continue anyway? [y/N] " yn
  case "$yn" in [Yy]*) ;; *) echo "Aborted."; exit 1;; esac
fi

# Check uncommitted changes
if [[ -n "$(git status --porcelain)" ]]; then
  echo "You have uncommitted changes in this working tree."
  echo "Please commit or stash them before running this script, or respond 'y' to continue and risk overwriting."
  read -p "Continue and commit anyway? [y/N] " cont
  case "$cont" in [Yy]*) echo "Proceeding with caution." ;; *) echo "Aborted."; exit 1;; esac
fi

# Create directories
mkdir -p src/_includes src/_data src/phd-in-progress src/field-notes src/unfinished-thoughts .github/workflows

# Write files
cat > package.json <<'EOF'
{
  "name": "gracewaiguchu-site",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "build": "eleventy",
    "start": "eleventy --serve"
  },
  "dependencies": {
    "@11ty/eleventy": "^1.0.0",
    "eleventy-plugin-rss": "^2.0.0"
  }
}
EOF

cat > .eleventy.js <<'EOF'
const pluginRss = require("@11ty/eleventy-plugin-rss");

module.exports = function(eleventyConfig) {
  eleventyConfig.addPlugin(pluginRss);

  // Passthroughs
  eleventyConfig.addPassthroughCopy("src/styles.css");
  eleventyConfig.addPassthroughCopy("src/favicon.svg");
  eleventyConfig.addPassthroughCopy("robots.txt");

  // Shortcodes & collections
  eleventyConfig.addShortcode("year", () => `${new Date().getFullYear()}`);

  eleventyConfig.addCollection("posts", function(collectionApi) {
    return collectionApi.getFilteredByTag("post").sort((a, b) => b.date - a.date);
  });

  return {
    dir: {
      input: "src",
      includes: "_includes",
      data: "_data",
      output: "_site"
    }
  };
};
EOF

cat > src/_data/site.json <<'EOF'
{
  "title": "Gracewaiguchu",
  "email": "wgrysie@gmail.com",
  "accent": "#6B8E6B",
  "url": "https://Gracewaiguchu.github.io"
}
EOF

cat > src/_includes/layout.njk <<'EOF'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <meta name="color-scheme" content="light dark">
  <title>{% if title %}{{ title }} — {{ site.title }}{% else %}{{ site.title }} — Notes & Fieldwork{% endif %}</title>
  <link rel="icon" href="/favicon.svg" type="image/svg+xml">
  <link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;700&family=Inter:wght@400;600&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="/styles.css">
</head>
<body>
  <a class="skip-link" href="#content">Skip to content</a>
  {% include "header.njk" %}
  <main id="content" class="container">
    {{ content | safe }}
  </main>
  {% include "footer.njk" %}
</body>
</html>
EOF

cat > src/_includes/header.njk <<'EOF'
<header class="site-header">
  <nav class="nav container">
    <a class="brand" href="/">{{ site.title }}</a>
    <div class="nav-links">
      <a href="/">Home</a>
      <a href="/about/">About</a>
      <a href="/phd-in-progress/">PhD in Progress</a>
      <a href="/field-notes/">Field Notes</a>
      <a href="/unfinished-thoughts/">Unfinished Thoughts</a>
      <a href="/conversations/">Conversations</a>
      <a href="/search/">Search</a>
    </div>
  </nav>
</header>
EOF

cat > src/_includes/footer.njk <<'EOF'
<footer class="site-footer container">
  <p>Contact: <a href="mailto:{{ site.email }}">{{ site.email }}</a> · <small>&copy; {{ year() }}</small></p>
</footer>
EOF

cat > src/index.md <<'EOF'
---
layout: layout.njk
title: Home
---

# I’m learning how to be attentive

This is where I follow questions: field notes, half‑formed ideas, and readings that change the way I notice the world. Nothing here is final; most of it is trying to become.

## Latest

- [PhD update — 2026-07-01](/phd-in-progress/2026-07-01-update/)
- [Tracks at dusk — 2026-06-20](/field-notes/2026-06-20-tracks/)
- [On being provisional — 2026-05-05](/unfinished-thoughts/2026-05-05-fragment/)

## Why this site

Personal writing that moves between science, travel, daily life, reading, people, and the slow work of research. Expect rough drafts, honest uncertainty, and the occasional field photograph.
EOF

cat > src/about.md <<'EOF'
---
layout: layout.njk
title: About
---

I’m a PhD researcher working at the intersection of conservation and behaviour. This site is a public notebook: notes from the field, drafts of thinking, and the reading that nudges my attention in new directions. I try to be honest about uncertainty and to keep the writing human rather than institutional.

### What I write here

- PhD in Progress — project updates, methods, reading lists
- Field Notes — short dated observations from the field
- Unfinished Thoughts — raw fragments and early drafts
- Conversations — ways to reach me and recent dialogues

**Quick note:** nothing here contains secrets or private data. If you want to reach me, email is best.
EOF

cat > src/conversations.md <<'EOF'
---
layout: layout.njk
title: Conversations
---

If you want to reach me, email is the most reliable: <a href="mailto:{{ site.email }}">{{ site.email }}</a>. I’m also open to conversations by DM on Mastodon/Twitter — link coming soon.
EOF

cat > src/phd-in-progress/index.md <<'EOF'
---
layout: layout.njk
title: PhD in Progress
---

Short updates from the lab and the field. Technical enough to be useful, plain enough to be readable.

### Recent updates

- [2026-07-01 — Early analysis and next steps](/phd-in-progress/2026-07-01-update/)
EOF

cat > src/phd-in-progress/2026-07-01-update.md <<'EOF'
---
layout: layout.njk
title: 2026-07-01 — Early analysis and next steps
date: 2026-07-01
tags: [post]
---

Some notes from a recent run of analyses. The signal is noisier than I expected; I’m revisiting the preprocessing and considering a different model for activity patterns. The immediate next step is a small experiment to test detector sensitivity in shaded locations.
EOF

cat > src/field-notes/index.md <<'EOF'
---
layout: layout.njk
title: Field Notes
---

Short dated observations from the field. Each entry begins with what happened and ends with a small reflection.

- [2026-06-20 — Tracks at dusk](/field-notes/2026-06-20-tracks/)
EOF

cat > src/field-notes/2026-06-20-tracks.md <<'EOF'
---
layout: layout.njk
title: 2026-06-20 — Tracks at dusk
date: 2026-06-20
tags: [post]
location: Northern ranges
---

The light was flat and the spoor was readable only where the sand held its shape. I followed a string of half-prints that suggested a small canid walking with a limp. It reminded me how much of fieldwork is learning to notice absences as much as presences.
EOF

cat > src/unfinished-thoughts/index.md <<'EOF'
---
layout: layout.njk
title: Unfinished Thoughts
---

Fragments, failed experiments, and early drafts. Read with the understanding that these are intentionally provisional.

- [2026-05-05 — On being provisional](/unfinished-thoughts/2026-05-05-fragment/)
EOF

cat > src/unfinished-thoughts/2026-05-05-fragment.md <<'EOF'
---
layout: layout.njk
title: 2026-05-05 — On being provisional
date: 2026-05-05
tags: [post]
---

Drafts are how I keep a question alive. This is not about publishing polished answers but about making a place where a question can sit and be fed.
EOF

cat > src/styles.css <<'EOF'
/* Styles — Merriweather for body, Inter for headings. Accent: sage #6B8E6B */
:root{ --bg:#f7f6f4; --text:#222; --muted:#666; --accent:#6B8E6B }
*{box-sizing:border-box}
body{font-family:'Merriweather', Georgia, serif;background:var(--bg);color:var(--text);margin:0;line-height:1.6}
.container{max-width:720px;margin:2.4rem auto;padding:0 1rem}
.site-header{background:#fff;border-bottom:1px solid #e6e3df}
.nav{display:flex;align-items:center;justify-content:space-between;padding:0.6rem 1rem}
.brand{font-family:'Inter',system-ui,Arial;font-weight:600;color:var(--accent);text-decoration:none}
.nav-links a{margin-left:0.8rem;color:var(--text);text-decoration:none}
h1,h2,h3{font-family:'Inter',system-ui,Arial;margin-top:0;color:#111}
.lede{font-size:1.05rem;color:#333}
.meta{color:var(--muted);font-size:0.95rem}
footer.site-footer{padding:1.2rem 0;color:var(--muted);border-top:1px solid #e6e3df}
.skip-link{position:absolute;left:-999px;top:auto;width:1px;height:1px;overflow:hidden}
.skip-link:focus{left:1rem;top:1rem;width:auto;height:auto;background:#000;color:#fff;padding:0.25rem 0.5rem}
EOF

cat > src/favicon.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
  <rect width="64" height="64" fill="#6B8E6B" rx="8"/>
  <circle cx="32" cy="28" r="12" fill="#fff" opacity="0.95"/>
</svg>
EOF

cat > robots.txt <<'EOF'
User-agent: *
Allow: /
EOF

cat > src/search.json.njk <<'EOF'
---
layout: null
permalink: "search.json"
---
[
{% for item in collections.posts %}](#)*

