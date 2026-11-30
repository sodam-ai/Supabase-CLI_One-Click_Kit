# Beginner's Guide — For First-Time Supabase Users

New to computers or programs? No problem. **Just press numbers.**
Read this once, top to bottom.

> 🇰🇷 Korean version of this guide: **`왕초보가이드.md`**
> 📘 For more tables & commands, see **`README.en.md`**.

---

## 0. What is this?

- **Supabase** : an online service that lends you a *data store, login (auth), and file storage* for
  building a website or app.
- **CLI** : means "a program you control with commands." Normally you'd type text into a black window.
- **This kit** : a **Korean-first number menu** (with English labels) that runs those hard commands for you.

> In one line: *a tool that uses a number menu instead of hard commands to run Supabase.*
> ✅ **No administrator rights needed.** No "allow changes?" prompt appears, so relax.

### Nice to have ready
- A **Windows 10 or 11** computer, an **internet connection**
- A **free Supabase account** (1-minute sign-up in 0-1 below)
- (Optional) **Docker** — only for *previewing on your own computer*. You **don't need it at first.**

---

## 0-1. Sign up free before you start (1 min, no card)

To use your cloud project, you first need a **free Supabase account**.

1. Open **supabase.com** in your browser.
2. Click **Start your project** (or Sign up) → using a Google/GitHub account is easiest.
3. Click **New Project** → enter a name and password, pick a nearby region → create.
4. Once created, remember where your **Project ID** is:
   - **Bottom-left Settings (gear) → General → Reference ID**
   - A short letters+numbers string (e.g. `abcdefghijklmnop`). You'll paste it in menu `4`.

> The free plan is enough to start. It has limits (e.g. ~500MB database); exceeding them may pause the
> project or require a paid upgrade.

---

## 1. Getting started (most important)

1. In this folder, **double-click `시작하기.bat`**.
2. A black (or blue) window opens with a Korean menu (English labels included).
3. Near the top it tells you the **number to press now** (e.g. `>>> press [1] first`). Just follow it.

> ⚠️ **Do not double-click `INSTALL.bat` / `RUN.bat` / `UNINSTALL.bat` directly.** Those are internal engines.
> From start to finish, just press **`시작하기.bat`** — it handles install, login, and all features.

> **If a blue "Windows protected your PC" warning appears** → click **More info → Run anyway**.
> It's Windows' safety check for files downloaded from the internet. (This kit auto-unblocks them, and
> you can unblock again from menu `9`.)

---

## 2. One-time setup

### [1] First-time setup (install)

- Press `1` and Supabase installs automatically.
- **No admin rights needed** (it uses the safe Scoop method).
- Order: Scoop (installer helper) → Git → Supabase. **The first time takes a few minutes.** Don't close
  the window; wait.
- When done, you'll see text like "INSTALL COMPLETE".

> **If it still shows "not installed" after finishing?** Close the window and double-click `시작하기.bat`
> again. (Your computer needs to re-read the new program location — this is normal.)

### [2] Login

- Press `2` and a browser opens, or you paste a token (a secret pass).
- Just follow the on-screen instructions.
- ⚠️ **The token is like a password.** Be careful if you're sharing your screen.

> **If the browser won't open?**
> 1) Copy the URL (`https://...`) shown on screen and paste it into your browser's address bar, press Enter.
> 2) If that fails: log in at supabase.com → top-right account → **Access Tokens** → **Generate new token**
>    → copy the token → paste it into the black window prompt.

> **Even if login shows "not logged in,"** it was sometimes actually fine. This version now also checks the
> Windows **Credential Manager**, reducing false "not logged in" displays.

---

## 3. Start a project (pick one)

### The easier path — use your cloud project (no Docker) ⭐recommended

1. (From 0-1) Create a project on the Supabase website.
2. Press menu `4` and enter your **Project ID**.
   - Where to find it: website > your project > **Settings > General > Reference ID**
3. Done! You can now work with your cloud Supabase.

### Preview on your computer — local development (needs Docker)

1. Press menu `5`.
2. **Docker** must be installed and running.
   - If it isn't, the screen shows *"Method A / Method B"*. For beginners, **Method A (cloud project)** is easier.
   - To insist on local: install Docker Desktop from <https://www.docker.com/products/docker-desktop/> →
     run it → press `5` again.
3. On success you'll see text like **"Started supabase local development setup"** with some URLs.
   - **Studio (admin screen)**: open `http://localhost:54323` in your browser to view your local database.
   - **API URL**: `http://localhost:54321`

> What is Docker? — a program that creates a tiny virtual server inside your computer.
> It's large (several GB) and heavy to install, so **you don't need it at first.**

---

## 4. Common errors and fixes

> 💡 **When stuck, press menu `9` Troubleshooting first.** It re-checks your status and lets you unblock
> downloads and open the guide — all in one place.

| If you see | Meaning | Do this |
|---|---|---|
| `Supabase CLI is not installed` | Not installed yet | Install via menu `1` |
| Still "not installed" after installing | Location not read yet | Close window, re-run `시작하기.bat` |
| `Scoop install may need a terminal restart` | Needs a fresh window | Close and re-run |
| "Windows protected your PC" (blue warning) | Internet-file safety check | **More info → Run anyway**, or menu `9` "unblock downloads" |
| Browser won't open at login | Default browser/network issue | See "If the browser won't open?" in [2] above |
| `Cannot connect to the Docker daemon` | Docker not running | Start Docker (green), or use Method A |
| `Cannot find project ref` (similar) | Project not linked | Link first via menu `4` |
| `network` / `timeout` / `dial tcp` | Internet/firewall issue | Check internet; retry later on corporate networks; temporarily disable AV/firewall |
| Download seems stuck | Fetching a big file | Wait 1–2 min; if still stuck, close and retry |
| Update says "Version did not change" | Already latest, or the update failed | See "If update does not work" in `README.en.md` |

> When stuck, **closing the window and re-running `시작하기.bat`** fixes half of all problems.
> Tip: select and copy the error text so you can show it exactly when asking for help.

---

## 5. When you're done and want to remove it

- Press menu `8` to cleanly remove only Supabase (no admin rights).
- **Removed**: Supabase CLI, config folder (if you choose).
- **Kept**: Git, Docker, your own project files — don't worry.
- ⚠️ **Local database data is deleted.** Back up first if you need data stored by local development (Docker).
  Your cloud (remote) database stays as it is.

---

## 6. The Troubleshooting menu (`9`) in detail

This is the first place to go "when something doesn't work." Press menu `9` and you get:

- Your **computer's status** again (Scoop, Supabase, login, Docker).
- `1` **Unblock downloads** — reduces blue SmartScreen warnings.
- `2` **Re-check status** — refresh when a just-installed tool isn't recognized.
- `3` **How to close the window** — when it says "supabase not found."
- `4` **Open the guide** — opens this guide in Notepad.
- `0` Back.

---

## 7. Glossary (words you'll see in the full feature menu)

You don't need these at first. Look here only when a word in the advanced menu (`6`) puzzles you.

| Word | Plain meaning |
|---|---|
| **Migration** | The database structure's "change history" — a stacked record of tables created or changed. |
| **Edge Function** | A small program snippet that runs when called over the internet (add features without a server). |
| **Secret** | A **value to hide**, like a password or API key. Stored separately, not written in code. |
| **Schema** | The database "blueprint" — which tables have which columns. |
| **SSO** | "Log in once, enter many places" (corporate single sign-on). |
| **Bucket** | A "bin/folder" that holds files — a unit for organizing image/file storage. |

---

## 8. Safety rules to remember

- 🟠 In **custom command (`41`)**, `db` and `storage` commands run on **your own computer** by default.
  Add `--remote` to run them on the cloud project.
- 🔴 **Irreversible actions** (push to cloud DB, reset data, delete functions) are **deliberately kept out**
  of the Korean start menu. They appear only in the advanced (`6` full feature) menu and ask again before running.
- 💰 **`DB Push` changes your REAL cloud database.** This version now **requires uppercase `YES`** to proceed,
  making it safer. Always confirm you're linked to the right project. Exceeding the free limit (~500MB) may
  incur charges or be blocked.
- 🟡 Keep tokens/passwords hidden when screen-sharing.
- 🟢 When confused, exit with `0` anytime and restart from `시작하기.bat`.

Have a great day! 🎉
