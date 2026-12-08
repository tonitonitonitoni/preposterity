# Preposterity — The Kids’ Table

A reasonable establishment for unreasonable questions.

[Visit Preposterity](https://tonitonitonitoni.github.io/preposterity/)

## Publish a piece

1. Copy the [case study](templates/case-study.md), [editorial](templates/editorial.md), or [exhibit](templates/exhibit.md) template into `src/content/pieces/` as a `.md` file. Use `.mdx` when the piece needs an Astro component.
2. Set the title, description, room, type, publication date in `YYYY-MM-DD` format, and a unique lowercase slug such as `four-factorial`. Add the approved public text. Use a section titled “The Margin” for assumptions, sources, limitations, evidence and corrections. Wrap inline math in single dollar signs and put display math between lines containing double dollar signs.
3. Preview locally with Node 24 or later. Run `npm ci` and `npm run dev`, then open the site's `/preposterity/` path.
4. Commit and push to `main` or merge a pull request into `main`. [GitHub Actions](https://github.com/tonitonitonitoni/preposterity/actions) builds and deploys the site automatically.

The collection publishes each piece to `/preposterity/read/<slug>/` and adds it to its room. Keep the slug after publication so links continue to work when the title, format, filename, or room changes. Approved material from other projects can use the same front matter and Markdown or MDX body.

Run `npm run build` to render the static site locally. The Pages source is GitHub Actions.

## Reading preferences

| Principle | Meaning |
| --- | --- |
| Non-imposition | Use the browser’s default typeface until a reader chooses Liberation Serif or Sans. |
| Explicit choice | Wait for a reader to select a different typeface. |
| Reversibility | Choose “Browser default” to clear the saved typeface. |
| Persistence | Store the chosen typeface in the current browser. |
| Non-interference | Respect browser sizing, zoom, user styles and accessibility settings. |
| Discoverability | Keep the control in the footer on every page. |
