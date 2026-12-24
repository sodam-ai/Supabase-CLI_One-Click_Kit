# Supabase CLI One-Click Kit

The easiest way to **install, run, use, and remove the Supabase CLI** on Windows.
You don't need to know any commands — **just pick a number in the Korean-first menu** (English labels included).

> **What is Supabase?** — An online service that gives your website/app a **database, login (auth),
> and file storage** all at once. The **CLI** is a small command program that lets you control it from
> your computer, and **this kit** is a number menu that runs those hard commands for you.

> ✅ **No administrator rights required (safe).** Everything installs into your user folder only — no
> "Do you want to allow this app to make changes?" prompt.

---

> 🪟 **Double-clicking now opens a dashboard window:** `시작하기.bat` (home) · `INSTALL.bat` (install) ·
> `RUN.bat` (all features) · `UNINSTALL.bat` (uninstall). The window text is Korean.
> Install, new project, link, local start/stop and uninstall run in the window; login and the other
> features open the classic console at that menu number. Without Edge or Chrome, or if the window cannot
> open, you get the classic console. To use it directly, run `RUN.bat --classic`.
> The screens and steps below describe the **classic console**.

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Required programs (mostly auto-installed)](#2-required-programs-mostly-auto-installed)
3. [Download & where to put the folder](#3-download--where-to-put-the-folder)
4. [Quick start (3 steps)](#4-quick-start-3-steps)
5. [Menu at a glance (run / use / operate)](#5-menu-at-a-glance-run--use--operate)
6. [Full workflow](#6-full-workflow)
7. [What command each menu actually runs](#7-what-command-each-menu-actually-runs)
8. [Troubleshooting](#8-troubleshooting)
9. [How to uninstall](#9-how-to-uninstall)
10. [Safety notes (irreversible actions)](#10-safety-notes-irreversible-actions)
11. [Files & document locations](#11-files--document-locations)
12. [License, copyright & commercial use](#12-license-copyright--commercial-use)

> 📄 For a gentler, step-by-step walkthrough, see **`GUIDE.en.md`**.
> 🇰🇷 Korean: **`README.md`** (full) · **`왕초보가이드.md`** (beginner guide).

---

## 1. Prerequisites

| Item | Required? | Notes |
|------|:--:|------|
| **Windows 10 or 11** | Required | This kit is Windows-only. |
| **Internet connection** | Required | Used to download tools and connect to Supabase. |
| **Free Supabase account + project** | Required to use a cloud project | See sign-up below (1 min, no card). |
| **Docker Desktop** | Optional | Needed **only for local preview (menu 5)**. If you only use a cloud project, you **don't need it**. |

### Sign up for Supabase (free, 1 min, no credit card)

1. Open [supabase.com](https://supabase.com) → **Start your project / Sign up** (Google/GitHub login works too).
2. Click **New Project** and create one (name, password; pick a nearby region).
3. Note your **Project ID (= Reference ID)** at: **Settings → General → Reference ID** (a short
   letters+numbers string, used later in menu `4`).

> The free plan is enough to start. It has limits (e.g. ~500MB database); exceeding them may pause the
> project or require a paid upgrade.

---

## 2. Required programs (mostly auto-installed)

When you press menu `1` (First-time setup), the following are installed **automatically and without admin
rights**, in order. You don't need to install them yourself.

| Program | Role | How it's installed |
|---------|------|--------------------|
| **Scoop** | A safe Windows package manager (installs to your user folder only) | Auto by menu `1` |
| **Git** | Used by Scoop to fetch Supabase | Auto by menu `1` |
| **Supabase CLI** | The core tool | Auto by menu `1` (`scoop install supabase`) |
| **Docker Desktop** | (Optional) for local development | Manual: <https://www.docker.com/products/docker-desktop/> |

> **Node.js is NOT required.** This kit installs via Scoop, so you don't need Node.js.
> (If all else fails, the kit also mentions an `npx supabase` fallback.)

---

## 3. Download & where to put the folder

1. Get this kit folder (if it's a zip, **extract it**), then keep the **whole folder** somewhere handy
   (e.g. Desktop or Documents).
2. All files must stay together for it to work. **Do not move `시작하기.bat` out on its own.**
3. Windows may "block" files downloaded from the internet; this kit **automatically unblocks** them on
   launch. If a blue warning still appears, see [Troubleshooting](#8-troubleshooting).

---

## 4. Quick start (3 steps)

1. **Double-click `시작하기.bat`** (the Korean launcher; English labels included).
2. Press the number the screen **recommends ("추천: N")** — usually `1` install → `2` login.
3. Done! The screen always tells you "what to press next," so there's no order to memorize.

> ⚠️ **Do not double-click `INSTALL.bat` / `RUN.bat` / `UNINSTALL.bat` directly.** They are internal
> engines. Always start from **`시작하기.bat`**, which guides install → login → all features in order.

---

## 5. Menu at a glance (run / use / operate)

Double-clicking `시작하기.bat` shows the menu below. The top shows your **current state (installed/login)**
and a **recommended next number**.

| No. | Menu | What it does | Notes |
|:--:|------|--------------|------|
| **1** | First-time setup | Install Supabase (Scoop→Git→Supabase) | One-time. No admin needed |
| **2** | Login | Connect your Supabase account | Needed before using a cloud project |
| **3** | New project | Create Supabase config files in this folder | Does not delete your files |
| **4** | Link project | Connect to an existing online project | Needs your **Project ID** |
| **5** | Start local dev | Preview on your own computer | **Requires Docker** |
| **6** | Full feature menu | All 41 advanced features | Includes irreversible actions — be careful |
| **7** | Open the guide | Opens the beginner guide in Notepad | |
| **8** | Uninstall | Cleanly remove only Supabase | Keeps Git, Docker, your files |
| **9** | **Troubleshooting** | **Status check + self-fix (start here when stuck!)** | Unblock files, re-check, open guide |
| **0** | Exit | Close the window | |

> **Improved login detection**: the login token is usually stored in the **Windows Credential Manager**.
> This kit checks both that store and the token file, fixing the old issue where a logged-in user was
> wrongly shown as "not logged in."

---

## 6. Full workflow

```
[Double-click 시작하기.bat]
        │
        ▼
   (1) First-time setup ── install Supabase
        │
        ▼
   (2) Login ──────────── connect your account
        │
        ├───────────────┐
        ▼               ▼
 (4) Link project    (3) New project
  = use your cloud DB   = start fresh in this folder
  (no Docker)              │
        │               ▼
        │        (5) Start local dev (needs Docker)
        │           Studio: http://localhost:54323
        ▼
   (6) Do real work in the Full feature menu
        │   (migrations, functions, secrets, DB...)
        ▼
   (8) Uninstall when done / (9) Troubleshoot if stuck
```

Recommended beginner path: **1 install → 2 login → 4 link → 6 full features** (use a cloud project, no Docker).

---

## 7. What command each menu actually runs

For the curious — you never have to type these yourself.

| Menu / action | Actual command |
|---------------|----------------|
| 1 First-time setup | `scoop install supabase` (auto-prepares Scoop & Git) |
| 2 Login | `supabase login` |
| Logout (in Full menu) | `supabase logout --yes` *(clears Credential Manager + file)* |
| 3 New project | `supabase init` |
| 4 Link project | `supabase link --project-ref <PROJECT_ID>` |
| 5 Start local dev | `supabase start` *(needs Docker)* |
| Stop local dev | `supabase stop` |
| Status | `supabase status` |
| DB pull | `supabase db pull --remote` |
| **DB push (remote)** | `supabase db push --remote` *(🔴 changes your REAL cloud DB — requires uppercase `YES`)* |
| DB reset (local) | `supabase db reset` *(local only)* |
| New migration | `supabase migration new <name>` |
| Apply migrations | `supabase migration up` |
| New function | `supabase functions new <name>` |
| Deploy function | `supabase functions deploy <name>` |
| Secrets list/set | `supabase secrets list` / `supabase secrets set` |
| Generate types | `supabase gen types typescript` *(local)* / `... --remote=<project ID>` *(cloud)* |
| Projects list | `supabase projects list` |
| Version | `supabase --version` |
| Update (item `4` in the Full feature menu) | `scoop update supabase` |
| Full help | `supabase --help` |

> All 41 features are selectable by number in menu `6` (Full feature menu).

### ⚠️ What changed in Supabase CLI 3.x

- **`db` and `storage` commands run against your LOCAL stack unless you name a target.** Add `--remote` to use the cloud
  project. The kit adds it for the cloud items in the Full feature menu (DB pull/push/dump, migration list, storage,
  statistics report). In **`41` custom command** you must add it yourself.
- A new project gets `supabase/config.jsonc` instead of `supabase/config.toml`. The kit recognizes both.
- According to the official guide, an old `config.toml` with an `[inbucket]` section makes start and DB commands fail.
  Rename it to `[local_smtp]`.
- The kit's menus target 3.x. If you are on 2.x, update with item `4` in the Full feature menu.
- Full list of changes: <https://supabase.com/docs/guides/local-development/cli/migrating-to-v3>

---

## 8. Troubleshooting

**Easiest first step**: press menu **`9` Troubleshooting**. It re-checks your status and lets you unblock
downloaded files, refresh, and open the guide — all in one place.

| If you see | Meaning | Do this |
|---|---|---|
| `Supabase CLI is not installed` | Not installed yet | Install via menu `1` |
| Still shows "not installed" after install | New location not read yet | Close the window, double-click `시작하기.bat` again |
| `Scoop install may need a terminal restart` | Needs a fresh window | Close and re-run |
| "Windows protected your PC" (blue warning) | Internet-file safety check | **More info → Run anyway**, or menu `9` "unblock downloads" |
| Browser won't open at login | Default browser/network issue | Copy the URL shown and paste it into your browser (guide step 2) |
| `Cannot connect to the Docker daemon` | Docker not running | Start Docker Desktop (green), or use a cloud project (2→4) |
| `Cannot find project ref` / not linked | Project not linked | Link first via menu `4` |
| `network` / `timeout` / `dial tcp` | Internet/firewall issue | Check internet; on a corporate network retry later; temporarily disable AV/firewall |
| Update says "Version did not change" | Already latest, or the update failed | Read the Scoop messages above; see "If update does not work" below |
| "Scoop cannot find a Supabase install" | Scoop points to a different folder, or Supabase was not installed via Scoop | Check `scoop list`, then see "If update does not work" |

> When stuck, **closing the window and re-running `시작하기.bat`** fixes half of all problems.
> Tip: select and copy the error text so you can show it exactly when asking for help.

### If update does not work

1. **You see `Your local changes to the following files would be overwritten by merge`** — a Scoop bucket (app list)
   folder has modified files, so new lists cannot be downloaded. Scoop may then report an old version as "latest".
   Run these two lines in a terminal, then update again. (`stash` keeps the changes instead of deleting them.
   If the message refers to a bucket other than `main`, use that name.)
   ```
   git -C "%USERPROFILE%\scoop\buckets\main" stash
   scoop update
   ```
2. **`scoop list` does not show supabase** — check that `root_path` in `%USERPROFILE%\.config\scoop\config.json`
   points to your real Scoop folder (usually `%USERPROFILE%\scoop`). Copy the file before editing it.
3. **Another window is running Supabase** — close it and retry.

---

## 9. How to uninstall

- Press menu **`8`** (Uninstall) to cleanly remove only Supabase (no admin rights).
- **Removed**: Supabase CLI, and (if you choose) its config folder.
- **Kept**: Git, Docker, and your own project files — don't worry.
- ⚠️ **Local database data IS deleted.** Uninstall runs `supabase stop --no-backup`, so **back up first** if you need
  data stored by local development (Docker). Your cloud (remote) database is not touched.

---

## 10. Safety notes (irreversible actions)

- 🔴 **Irreversible actions** (push to cloud DB, reset data, delete functions) are **deliberately kept out
  of the Korean start menu (1–9).** They appear only in the Full feature menu (`6`) and **ask for
  confirmation** before running.
- 💰 **`DB Push` changes your REAL (remote) cloud database.** This version now **requires you to type
  uppercase `YES`** to proceed. Make sure you're linked to the right project. Exceeding the free limit
  (~500MB) may incur charges or be blocked.
- 🟡 Your **login token** is like a password. Keep it hidden while screen-sharing.
- 🟢 When confused, exit with `0` anytime and restart from `시작하기.bat`.

---

## 11. Files & document locations

What's inside this kit folder:

| File | Description |
|------|-------------|
| **시작하기.bat** | 👉 **Start here** (Korean menu screen) |
| 왕초보가이드.md / .pdf | Step-by-step beginner guide (Korean) |
| README.md / .pdf | Full guide (Korean) |
| README.en.md / .pdf | Full guide (English, this document) |
| GUIDE.en.md / .pdf | Beginner guide (English) |
| lib\start.ps1 | The actual Korean menu logic (no need to open) |
| INSTALL.bat | Install engine — *not for direct double-click* |
| RUN.bat | 41-feature advanced menu — *not for direct double-click* |
| UNINSTALL.bat | Safe uninstall engine — *not for direct double-click* |
| LICENSE | This kit's license (Apache-2.0) |
| NOTICE | Copyright, trademark & third-party attribution |

> Documents sit at the top of the kit folder as **MD + PDF pairs**. The content is identical.

---

## 12. License, copyright & commercial use

> The following is summarized with a **strict** reading. For the full text, see `LICENSE`/`NOTICE` and each
> tool's official repository.

### This kit
- **License: Apache License 2.0** — © 2026 SoDam AI Studio. Free to use, modify, and redistribute
  (keep the license and copyright notices; state your changes).

### Third-party tools this kit helps you install/use (the kit does NOT redistribute them — they download from official sources)

| Tool | License | Commercial use |
|------|---------|----------------|
| **Supabase CLI** (© Supabase, Inc.) | **MIT** | Free (commercial use allowed) |
| **Scoop** | **Unlicense / MIT** | Free |
| **Git** | **GPLv2** | Free (as a tool) |
| **Docker Desktop** (optional) | **Docker Subscription Service Agreement** | ⚠️ **See note below** |

### ⚠️ Docker Desktop commercial-use note (please verify)

Docker Desktop is **free** for personal use, education, non-commercial open source, **or** small businesses
(**fewer than 250 employees AND less than US $10,000,000 in annual revenue**).
Organizations that exceed **either** threshold (250+ employees **or** $10M+ revenue) need a **paid
subscription (Pro/Team/Business)** for commercial use.
Verify the current terms here: <https://docs.docker.com/subscription/desktop-license/>

> Docker Desktop is **optional**. If you only use a cloud project (menu 2→4), Docker isn't needed and this
> condition doesn't apply to you.

### Trademark & unofficial notice
- **"Supabase" is a trademark of Supabase, Inc.** **"Docker" is a trademark of Docker, Inc.**
- This kit is an **unofficial helper** and is **not** affiliated with, sponsored by, or endorsed by
  Supabase, Inc. or Docker, Inc.
- This kit **does not redistribute** those tools. Each tool is downloaded **from its official source**
  onto your own machine, and each tool's own license, terms, and pricing apply.
