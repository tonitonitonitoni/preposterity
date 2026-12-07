# Preposterity — The Kids’ Table

A respectable establishment for unreasonable questions.

[Visit Preposterity](https://tonitonitonitoni.github.io/preposterity/)

## Publish a piece

1. Copy the [case study](templates/case-study.md), [editorial](templates/editorial.md), or [exhibit](templates/exhibit.md) template into `src/content/pieces/` as a `.md` file. Use `.mdx` when the piece needs an Astro component.
2. Set the title, description, room, type, publication date in `YYYY-MM-DD` format, and a unique lowercase slug such as `four-factorial`. Add the approved public text. Wrap inline math in single dollar signs and put display math between lines containing double dollar signs.
3. Preview locally with Node 24 or later. Run `npm ci` and `npm run dev`, then open the site's `/preposterity/` path.
4. Commit and push to `main` or merge a pull request into `main`. [GitHub Actions](https://github.com/tonitonitonitoni/preposterity/actions) builds and deploys the site automatically.

The collection publishes each piece to `/preposterity/read/<slug>/` and adds it to its room. Keep the slug after publication so links continue to work when the title, format, filename, or room changes. Approved material from other projects can use the same front matter and Markdown or MDX body.

Run `npm run build` to render the static site locally. The Pages source is GitHub Actions.
