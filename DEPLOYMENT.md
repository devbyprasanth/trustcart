# TrustCart Deployment Guide

TrustCart uses the same two-workflow CI/CD setup as `prasanth-portfolio`:

- [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) — Analyze, Build Web & Deploy to **Cloudflare Pages** (`--project-name=trustcart-store`)
- [`.github/workflows/android-build.yml`](.github/workflows/android-build.yml) — Analyze, Build Release APK & Publish to the rolling **`latest`** GitHub Release

---

## Direct Latest Android APK Link (Anywhere, Anytime)

```text
https://github.com/devbyprasanth/trustcart/releases/download/latest/app-release.apk
```

> Every push to `main` (or manual **Run workflow**) overwrites this same `latest` release with the newest `app-release.apk`.

---

## Complete One-Time Automatic Setup Steps

### 1. Create the Cloudflare Pages project (`trustcart-store`)
1. Go to [Cloudflare Dashboard](https://dash.cloudflare.com/) -> **Workers & Pages** -> **Create**.
2. Choose **Pages** -> **Upload assets** (Direct Upload).
3. Set the project name to **`trustcart-store`** (matches `--project-name=trustcart-store` in `deploy.yml`).
4. Note your live URL will be: `https://trustcart-store.pages.dev`

### 2. Get Cloudflare API Token & Account ID
1. **Account ID**: Visible on the Cloudflare Dashboard right sidebar (or in the URL after `dash.cloudflare.com/`).
2. **API Token**: **My Profile** -> **API Tokens** -> **Create Token** -> **Create Custom Token**:
   - Permission: `Account` -> `Cloudflare Pages` -> `Edit`
   - Copy the token.

### 3. Add GitHub Secrets in `devbyprasanth/trustcart`
Go to `https://github.com/devbyprasanth/trustcart/settings/secrets/actions` and add:
- `CLOUDFLARE_API_TOKEN` = your Cloudflare API token
- `CLOUDFLARE_ACCOUNT_ID` = your Cloudflare Account ID

*(You can copy the exact same values you used in `prasanth-portfolio`!)*

### 4. Verify GitHub Actions Permissions
Go to `https://github.com/devbyprasanth/trustcart/settings/actions`:
- Under **Workflow permissions**, ensure **Read and write permissions** is allowed (the workflow also declares `permissions: contents: write`).

### 5. Push to `main`
Commit and push these files to `main`:
- `.github/workflows/deploy.yml`
- `.github/workflows/android-build.yml`
- `web/_headers`
- `DEPLOYMENT.md`

Both workflows will run automatically!
- Check status at: `https://github.com/devbyprasanth/trustcart/actions`
- Web live at: `https://trustcart-store.pages.dev`
- Latest APK always at: `https://github.com/devbyprasanth/trustcart/releases/download/latest/app-release.apk`
