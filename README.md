# OMEGA // 14 — GitHub Pages Production & Hosting Guide

## 1. Production Changes Applied

Your site has been prepared for static hosting on GitHub Pages with no runtime CSS compiler or oversized inline assets:

| Area | Before | After |
| :--- | :--- | :--- |
| Entry point | `code.html` | `index.html` (GitHub Pages default) |
| Tailwind CSS | Play CDN (`cdn.tailwindcss.com`) + inline config | Compiled & minified `assets/styles.css` (Tailwind v3.4 + `@tailwindcss/forms` + `@tailwindcss/container-queries`) |
| Brand emblem | 1.2 MB inline Base64 JPEG (`data:image/jpeg;base64,...`) | External optimized 256×256 JPEG (`assets/omega-emblem.jpg`, ~23 KB) + `<link rel="icon">` |
| Layout sizing | Fixed `min-h-[1024px]` | Responsive `min-h-screen` |
| HN `SITE:` button | Appended `site:` without updating `LIVE_URL_PREVIEW` | Calls `updateUrlPreviews()` after injecting `site:` |
| HN `SYNC_RSS` | Direct `news.ycombinator.com/rss` fetch only (blocked by CORS on static hosts) | Tries RSS, falls back to CORS-enabled official HN Firebase API (`LIVE_API`), then embedded seed (`LOCAL_RSS`) |
| Form submit | Unchecked `.value` read on `udm` radio | Null-safe `?.value \|\| '14'` fallback |
| Jekyll bypass | Missing | `.nojekyll` included at root |

---

## 2. Repository File Layout

Upload the contents of the production folder directly to the root of your GitHub repository:

- `index.html` — Production HTML entry point
- `assets/styles.css` — Compiled, minified Tailwind CSS + CRT/grid/icon utility styles
- `assets/omega-emblem.jpg` — Optimized emblem & favicon
- `.nojekyll` — Disables Jekyll processing on GitHub Pages
- `.gitignore` — Excludes `node_modules/` and `.serve_port` if you rebuild locally
- `package.json`, `tailwind.config.js`, `src/input.css` — Source config if you want to edit classes and recompile CSS later
- `serve.py` — Updated local Python preview server (`index.html`)

---

## 3. Deploying to GitHub Pages

### Option A: GitHub Web Interface (Fastest)

1. Create a new repository on GitHub (e.g., `omega-14`). Public repositories get free GitHub Pages on all plans.
2. Unzip `omega_cyber_vampire_matrix_prod.zip` on your computer.
3. In your new GitHub repository, click **Add file → Upload files**.
4. Drag and drop **all files and folders** from inside the unzipped folder (including `index.html`, `assets/`, and `.nojekyll`) into the upload area, then click **Commit changes**.
5. Go to **Settings → Pages**.
6. Under **Build and deployment → Source**, choose **Deploy from a branch**.
7. Set **Branch** to `main` and **Folder** to `/ (root)`, then click **Save**.
8. Wait 1–2 minutes and refresh the **Settings → Pages** screen to see your live URL:
   - User/Org site (`username.github.io` repo): `https://<username>.github.io/`
   - Project site (any other repo name): `https://<username>.github.io/<repo-name>/`

### Option B: Git CLI

Run these commands from inside the unzipped production folder:

```bash
git init -b main
git add .
git commit -m "Deploy OMEGA // 14 production site"
git remote add origin https://github.com/<username>/<repo-name>.git
git push -u origin main
```

Then enable **Settings → Pages → Deploy from a branch (`main` / `/ (root)`)** in the GitHub repository settings.

---

## 4. Custom Domain (Optional)

1. In **Settings → Pages → Custom domain**, enter your domain (e.g., `search.example.com`) and click **Save** (GitHub automatically creates a `CNAME` file in your repo).
2. Point your DNS records to GitHub Pages (`CNAME` record to `<username>.github.io` for subdomains, or GitHub's `A` records for apex domains).
3. Enable **Enforce HTTPS** once the TLS certificate finishes provisioning.

---

## 5. Local Preview & Rebuilding Tailwind (Optional)

To test locally before pushing:

```bash
python3 serve.py
```

If you modify Tailwind utility classes in `index.html` or `src/input.css` later, recompile `assets/styles.css`:

```bash
npm install
npm run build:css
```

---

## 6. Static Hosting Notes (CORS & Live RSS)

- **Hacker News (`SYNC_RSS`)**: Browsers block direct `fetch()` calls to `https://news.ycombinator.com/rss` from static origins due to CORS. On GitHub Pages, `SYNC_RSS` automatically falls back to the official CORS-enabled Hacker News Firebase API (`LIVE_API: 30`) so live stories still load in the browser, and falls back to the embedded XML snapshot (`LOCAL_RSS: 30`) if offline.
- **Hackaday (`SYNC_RSS`)**: `https://hackaday.com/blog/feed/` does not send CORS headers for third-party static origins. Clicking `SYNC_RSS` on GitHub Pages will safely fall back to the embedded Hackaday snapshot (`LOCAL_RSS: 7`). If you want live Hackaday updates on a static host, you can point `hadSyncBtn` to a scheduled GitHub Action that fetches the XML into `assets/hackaday.xml` on a cron schedule.
