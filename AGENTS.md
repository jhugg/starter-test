# Notes for whoever edits this site

The website is the `site` folder, published exactly as it is. There is no build step and nothing to install.

- The header, the menu and the footer are written out in every page (`index.html`, `about.html`, `contact.html`, `404.html`). A change to any of them belongs in all four. The menu marks the current page with `aria-current="page"`.
- Links between pages never start with a slash: `about.html`, `images/photo.jpg`, and `./` for the home page. The site is served from a folder, and a draft's preview from a deeper one.
- Colours and fonts are named once at the top of `site/styles.css` and used by name everywhere else.
- Pictures go in `site/images`. Nothing in `site` may be called `_drafts`.
- `.github` holds how the site is published. It isn't part of the website.

`README.md` says more under "How the site is put together".
