# Starter site

A small website (a home page, an about page and a contact page) that is set up to be changed with Site Builder: you say what you want in plain words, see it in a private draft, and publish it when you are happy.

It runs on GitHub alone. There is no other account to open and nothing to pay for.

## Getting your own site online

You do this once. It takes about five minutes.

1. **Make your copy.** On the starter's page on GitHub, press **Use this template**, then **Create a new repository**. Give it a name and leave it **Public**. (On GitHub's free plan only public repositories can be websites.) If you are already reading this in your own copy, that step is done.

2. **Turn on GitHub Pages.** In your copy, open **Settings**, then **Pages**. Under **Build and deployment**, set **Source** to **Deploy from a branch**, choose the branch **gh-pages** and the folder **/ (root)**, and press **Save**.

   If **gh-pages** isn't in the list yet, wait a minute and reload the page: it is made the first time the site publishes itself, which starts as soon as your copy exists.

3. **Let Site Builder see it.** Sign in to Site Builder with your GitHub account and give it access to the new repository when GitHub asks which ones.

About a minute after step 2 your site is on the web, at the address shown at the top of **Settings**, **Pages**. It looks like `https://your-name.github.io/your-site/`.

## Changing the site

In Site Builder, open the site and start a draft. Then either ask for what you want ("put our opening hours on the home page", "make the buttons dark blue") or switch on **Edit text**, click some words and type over them. Each change shows up in the draft's preview about a minute later. Nothing reaches the real site until you publish the draft.

Everything here is a placeholder: the name, the words, the picture, the colours. Replace all of it.

## How the site is put together

This part is for whoever changes the files, person or AI.

- **The `site` folder is the website.** Every file in it is published exactly as it is. There is nothing to install and nothing to build.
- **One file per page.** `index.html` is the home page; `about.html` and `contact.html` are the others; `404.html` is shown for an address that doesn't exist.
- **The top and bottom of the page are repeated in every file.** The site's name, the menu and the footer are written out in each of the four pages. A change to any of them has to be made in all four, and the menu marks the page you are on with `aria-current="page"`.
- **Links never start with a slash.** The site is served from a folder (`/your-site/`), and a draft's preview from a deeper one, so a link to another page is written `about.html` and the home page is `./`. A link such as `/about.html` would leave the site.
- **The look is in `styles.css`.** The colours and fonts are named once at the top of that file and used by name everywhere else. To recolour the site, change them there.
- **Pictures go in `site/images`.** Keep each one under about 300 KB so pages stay quick on a phone. Don't name a folder `_drafts`: that name is taken by the previews.
- **To add a page,** copy `about.html`, change its title and contents, and add it to the menu in every page.
- **Leave `.github` alone** unless you mean to change how the site is published.

## How publishing works

The file `.github/workflows/publish.yml` runs every time something changes on GitHub:

| What changed | What happens |
| --- | --- |
| The `main` branch | The live site is replaced with what is in `site`. |
| A branch named `draft/something` | A preview of that draft is put up in a folder of its own. |
| A `draft/something` branch is deleted | Its preview is taken down. |

Each run also leaves a note on GitHub saying where the site went. That note is how Site Builder finds a draft's preview and knows when your change can be seen.

Some things worth knowing:

- **It takes about a minute.** Most of that is GitHub Pages catching up.
- **Previews are not secret.** Anyone who has a preview's address can open it. The addresses aren't listed anywhere and are marked so that search engines leave them out, but don't put anything in a draft that must stay private. The repository itself is public too.
- **The live site can look unchanged for up to ten minutes** to someone who had just visited, because browsers keep GitHub Pages' files that long. Everyone else sees the new version straight away. Previews don't have this delay: each version of a draft gets a new address.
- **Your own domain works.** Set it under **Settings**, **Pages**, **Custom domain**. Nothing in this repository needs to change.
- **If a change doesn't show up,** open the **Actions** tab. A red mark on a **Publish** run says what went wrong; a yellow note saying GitHub Pages isn't turned on means step 2 above was missed.

## Using Site Builder with a different site

Site Builder doesn't need this starter. It works with any website kept on GitHub that does the same three things:

1. The live site is published from the repository's main branch.
2. Pushing to a branch named `draft/something` publishes a preview of it at a public `https` address.
3. Each time, the workflow records a GitHub deployment for that branch and marks it `in_progress`, then `success` with the preview's address as its `environment_url` (or `failure`).

`publish.yml` here is a working example of all three, and the only part that is about GitHub Pages is the script it calls, `.github/scripts/publish.sh`.
