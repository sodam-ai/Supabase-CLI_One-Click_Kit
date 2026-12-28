# Supabase CLI One-Click Kit

[한국어](README.md) | **English**

A Windows helper that lets you **install, run, use and remove the Supabase CLI** with double-clicks and buttons.
You can start without knowing any commands.

![First-run screen. Status chips for install, login and linked project are at the top, with a large blue install button in the middle.](docs/images/01-home-first.png)

> This kit is an **unofficial helper**. It is not affiliated with, sponsored by, or endorsed by Supabase, Inc.
> The screenshots use example values (fake data). **The text in the window is Korean**; this document gives the Korean label next to its English meaning.

## Table of Contents

**For first-time users**

1. [Introduction](#1-introduction)
2. [Main features](#2-main-features)
3. [Prerequisites](#3-prerequisites)
4. [Required programs](#4-required-programs)
5. [Download](#5-download)
6. [Installation](#6-installation)
7. [Quick start](#7-quick-start)
8. [Running the kit](#8-running-the-kit)
9. [Settings](#9-settings)
10. [How to use](#10-how-to-use)
11. [How it works](#11-how-it-works)
12. [Commands](#12-commands)
13. [Workflow](#13-workflow)
14. [Architecture](#14-architecture)
15. [Security and data flow](#15-security-and-data-flow)
16. [Troubleshooting](#16-troubleshooting)
17. [FAQ](#17-faq)

**For developers and administrators**

18. [Test, build and deploy](#18-test-build-and-deploy)
19. [Files and documents](#19-files-and-documents)
20. [Update summary](#20-update-summary)
21. [Legal, copyright, license and commercial use](#21-legal-copyright-license-and-commercial-use)

---

## 1. Introduction

**Supabase** is an online service that rents you the database, login (authentication) and file storage a website or app needs.
The **Supabase CLI** is a command program for controlling that service from your computer.
**This kit** installs the CLI for you and turns its commands into buttons and menu numbers.

### Words to know

| Word | Meaning |
|---|---|
| CLI | A program you use by typing |
| Window (dashboard) | The screen with buttons that opens when you double-click |
| Black window | The Windows command window where you type |
| Local | On your own computer |
| Cloud (remote) | On Supabase's servers on the internet |
| Project | The Supabase unit that holds one database |
| Docker Desktop | A separate program needed to run Supabase locally |
| Scoop | A program installer for Windows |
| Migration | A file that records a change to the database structure |
| Edge Functions | Small programs that run on Supabase's servers |

## 2. Main features

| Feature | Description |
|---|---|
| Do it in the window | Install, link a project, deploy functions, delete functions and secrets, save the database and types to files, start and stop local, uninstall |
| 41-item menu | Account, version, database, migrations, functions, secrets, storage, type generation and more, each with a one-line description |
| Next step guide | Checks install, login and project link, then shows one large blue button |
| Choose a work folder | Work in the folder where your app code lives |
| Target check | Actions that change the cloud show which project; item 13 first shows the files it will upload |
| Failure help | Explains common causes in Korean and keeps the English original folded |
| Walkthrough | Shows the first-use order in four pictured steps |
| Docker auto start | Buttons that need Docker start Docker Desktop if it is off and wait up to 3 minutes |
| Troubleshooting screen | Checks each state and removes the download block |
| Careful uninstall | You pick what else to delete (local data, login info, npx cache) |
| Black-window fallback | If Edge and Chrome are missing or the window cannot open, a black-window menu opens instead |

![Screen after install, login and project link. The large button now shows what you can do, and there is a work folder row below.](docs/images/03-home-ready.png)

## 3. Prerequisites

### Computer

| Item | Detail |
|---|---|
| Operating system | **Windows 10 or 11** only. macOS and Linux are not supported |
| PowerShell | 5.1 or later (included in Windows) |
| Internet | Needed for installation and cloud features |
| Administrator rights | Not needed to install or remove the kit. Installing Docker Desktop (WSL) for the first time may ask for them |
| Environment actually checked | Windows 11 Home, Windows PowerShell 5.1, Supabase CLI 3.4.0. Other environments were not tested |

### Hardware needed only for features that use Docker

That means running things on your own computer, or saving the database to a file. Linking a cloud project and working with functions and secrets do not need Docker.

These are the conditions in the [official Docker Desktop installation guide](https://docs.docker.com/desktop/setup/install/windows-install/) (checked 2026-12-25).

| Item | Condition |
|---|---|
| CPU | 64-bit with SLAT, virtualization enabled in the BIOS |
| Memory | 8GB or more |
| Windows version | Officially listed: Windows 10 Pro, Enterprise, Education 22H2 (19045), Windows 11 Pro, Enterprise, Education 23H2 (22631) or later |
| Home edition | Not in the official list, and a note says Home and Education can run Linux containers only. Check the official guide before installing |
| WSL | 2.1.5 or later (check with `wsl --version`) |

### Accounts

| Item | Required? | Cost |
|---|---|---|
| Supabase account and project | **Only for cloud features.** Not needed for local-only work | A free plan exists |

Key free-plan limits: 500MB database, 1GB file storage, 50MB per uploaded file, 2 active projects, and projects are paused after 1 week of inactivity.
Terms can change, so check the [official pricing page](https://supabase.com/pricing) (checked 2026-12-25).

**How to sign up**

1. Go to [supabase.com](https://supabase.com) and click **Start your project**.
2. Create a project with **New Project**. Write down the **database password** you choose.
3. The **Project ID (Reference ID)** is on the General page of the project settings. It is 20 lowercase letters. In the window you pick your project from a list, so you do not need to memorize it.

## 4. Required programs

### Required (the kit installs them if missing)

| Program | Role | Install location | Official address |
|---|---|---|---|
| Scoop | Installer helper | `%USERPROFILE%\scoop` | [scoop.sh](https://scoop.sh) |
| Git | Used by Scoop to fetch its lists | Inside the Scoop folder | [git-scm.com](https://git-scm.com/downloads/win) |
| Supabase CLI | The core tool | Inside the Scoop folder | [Official guide](https://supabase.com/docs/guides/local-development/cli/getting-started) |

`%USERPROFILE%` means your user folder (`C:\Users\yourname`).

### Optional

| Program | When you need it | Where to get it |
|---|---|---|
| Docker Desktop | To run Supabase locally or save the database to a file (install it yourself) | [docker.com](https://www.docker.com/products/docker-desktop/) |
| Microsoft Edge or Google Chrome | To show the window (dashboard). Without them the black window is used | Edge is included in Windows, [Chrome](https://www.google.com/chrome/) |
| Node.js 20 or later | Only if Scoop installation fails and you run `npx supabase` yourself | [nodejs.org](https://nodejs.org/en/download) |

> A normal installation **does not need Node.js**.

## 5. Download

> The window (dashboard) exists **from v1.2.0**; the screens in this manual (project link first, work folder, pick from a list) are **from v1.3.0**. A `.7z` with only the files you need is on the [latest release](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/releases/latest) page (you may need an extractor such as 7-Zip).
> If you are new, **method 1** below is easier because Windows can extract it by itself.
> The v1.3.0 `.7z` does not have the [latest fixes](#20-update-summary) yet. **Method 1** downloads the latest `main`, which has them.

**Method 1: ZIP file (recommended for first-time users)**

1. Open the [repository page](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit).
2. Click the green **Code** button, then **Download ZIP**. ([Direct download](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/archive/refs/heads/main.zip))
3. Right-click the downloaded file and choose **Extract All**.
4. Keep the whole extracted folder somewhere handy (for example, Documents).

**Method 2: Git (developers)**

```bat
git clone https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit.git
```

**Folder notes**

- Do not move a single file out on its own. The `lib` folder must stay with it.
- Running from inside the ZIP without extracting does not work.
- Do not use the `%` or `!` sign in the folder name. Korean characters, spaces and parentheses are fine.
- At first this folder is the **work folder**. If your app code is in another folder, you can change it in the window ([10-3](#10-3-choose-the-work-folder)).

## 6. Installation

| Step | What to do | Normal result | If not |
|:--:|---|---|---|
| 1 | Double-click **`시작하기.bat`** ("start here") in the folder | The "Supabase 시작하기" window opens | On a blue warning, click **More info**, then **Run anyway** |
| 2 | Click the blue **[설치하기]** (Install) button | Three items to be installed are listed | See [section 16](#16-troubleshooting) |
| 3 | Read, then click **[설치 시작]** (Start install) | Progress text appears | Check your internet connection |
| 4 | Wait | "설치를 마쳤어요" (installed) and "성공했어요." (success) | Check the last lines of the progress text |
| 5 | Click **[처음 화면]** (Home) | The top shows "설치 됨 (version)" (installed) | Close the window and double-click again |

![Install screen. Scoop, Git and Supabase CLI are listed with a start-install button.](docs/images/02-install.png)

**What happens when you click [설치 시작]** (clicking is your consent)

1. If Scoop is missing, your account's PowerShell execution policy is set to `RemoteSigned`, and the installer is downloaded from `get.scoop.sh` and run.
2. If Git is missing, `scoop install git` runs.
3. After `scoop update`, the Supabase list (`https://github.com/supabase/scoop-bucket.git`) is added.
4. `scoop install supabase` runs and is checked with `supabase --version`.

If you run as administrator, a warning appears and the button becomes [그래도 설치] (install anyway). It is better to close the window and simply double-click.

**Checking the installation yourself** (developers): open a new command window and type `supabase --version`. A version number means it worked.

## 7. Quick start

Just press the window's **large blue button** in order. Its label changes with your state.

| Step | Button | What it does |
|:--:|---|---|
| 1 | 설치하기 (install) | Installs the required programs |
| 2 | 로그인 하기 (검은 창) (log in, black window) | Press Enter once in the black window, then paste the verification code shown in the browser |
| 3 | 내 프로젝트 연결하기 (link my project) | Click your project in the list once |
| 4 | 할 수 있는 일 보기 (see what you can do) | Pick a database, function or secret task |

No cloud project yet? Create one on the [Supabase 사이트] (Supabase site) first (see [how to sign up](#3-prerequisites)).
The **[따라 하기]** (walkthrough) button on the home screen shows the same order with pictures.

**To run things on your own computer (needs Docker Desktop):** open **[내 컴퓨터에서 돌려 보기]** (run on my computer) on the home screen, then click [이 폴더 준비하기] (prepare this folder) and [로컬 켜기] (start local). You can do cloud work without it.

## 8. Running the kit

**Open the kit folder in File Explorer and double-click.** No typing is needed.

| File | First screen | If the window cannot open |
|---|---|---|
| `시작하기.bat` (recommended) | Home | Korean number menu (0-9) |
| `INSTALL.bat` | Install | Install in the black window |
| `RUN.bat` | All features | 41-item menu in the black window |
| `UNINSTALL.bat` | Uninstall | Uninstall in the black window |

**To go straight to the black window** (type `cmd` in the address bar of the kit folder and press Enter)

```bat
시작하기.bat --classic
RUN.bat --classic
INSTALL.bat --classic
UNINSTALL.bat --classic
```

The black-window menu also runs in the work folder you chose in the window.

Closing the window also ends the helper program behind it. If a task is running, it continues to the end. A newly opened window cannot show that task's progress, though. If you press another action it says a task is running ("진행 중인 작업이 있어요") and lets you stop it. **[작업 중지] (stop task) cuts the running task off halfway**, so unless it is urgent, wait a while and press again.

## 9. Settings

Most users have nothing to change.

| Setting | Where | Detail |
|---|---|---|
| Local Supabase settings | `supabase\config.jsonc` (after [이 폴더 준비하기], prepare this folder) | Ports, login methods and so on. Stop and start local after changing it |
| Work folder | [폴더 바꾸기] (change folder) on the home screen | See [10-3](#10-3-choose-the-work-folder) |
| Always use the black window | Environment variable `KIT_CLASSIC=1` | No window is opened |
| Turn off CLI usage statistics | Command `supabase telemetry disable` or environment variable `SUPABASE_TELEMETRY_DISABLED=1` | The Supabase CLI sends usage statistics by default |
| Turn off CLI new-version notices | Environment variable `SUPABASE_NO_UPDATE_NOTIFIER=1` | Only hides the message |

An **environment variable** is a setting value passed to Windows programs. To keep it, type the following in a black window and **open a new window**.

```bat
setx SUPABASE_TELEMETRY_DISABLED 1
```

To undo, search Windows for "Edit environment variables for your account" and delete the entry.

If an old `supabase/config.toml` has an `[inbucket]` section, start and database commands fail with CLI 3.x. Rename it to `[local_smtp]`.
([3.x migration notes](https://supabase.com/docs/guides/local-development/cli/migrating-to-v3))

## 10. How to use

### 10-1. Log in

1. Click **[로그인 하기 (검은 창)]** (log in, black window). Buttons that say "(검은 창)" open a black window.
2. Press Enter in the black window and your browser opens.
3. Paste the verification code from the browser into the black window and press Enter.
4. Back in the window, "로그인 됨" (logged in) means success.

### 10-2. Link a cloud project

1. Click **[내 프로젝트 연결하기]** (link my project). If already linked, click **[다른 프로젝트 연결]** (link another project).
2. Click your project in the list once.
3. You should see "연결했어요" (connected), and the home screen shows **연결된 프로젝트: name** (linked project).
4. If it fails because the project asks for a password, click **[검은 창에서 연결하기]** (link in the black window).

![My project list screen. Project names and regions are shown as cards (example values).](docs/images/05-link.png)

### 10-3. Choose the work folder

The **work folder** is where `supabase` commands run. Change it when your app code (migrations, functions) is in a different folder from the kit. If you do not, the kit folder is used.

| You want to | How |
|---|---|
| Change the folder | Click **[폴더 바꾸기]** (change folder) on the home screen, pick a folder, then press OK |
| Go back to the kit folder | **[키트 폴더로 되돌리기]** (back to the kit folder) |
| Check the current folder | It is shown at the top right. **[폴더 열기]** (open folder) opens it |

- The chosen folder applies to the window, the black window and the `시작하기.bat` menu.
- **Each folder remembers its own linked project.** When you change folders, the linked project shown changes too.
- If the chosen folder disappears, the kit stops instead of running somewhere else. Put the folder back or choose again.
- Folders you cannot choose: a whole drive (such as `C:\`), network folders, anything inside Windows or Program Files, and names with `%`, `!` or characters the black window cannot read (such as emoji).
- The choice is saved in your Windows account. It stays when you unzip a new copy of the kit, and uninstalling does not remove it.

### 10-4. Pick from a list in the window

You pick from a list instead of typing names. Click **[할 수 있는 일 보기]** (see what you can do); **자주 쓰는 것** (frequently used) is at the top.

| You want to | No. | Steps |
|---|:--:|---|
| Upload functions to the cloud | 24 | Pick a function (or all of them) and confirm |
| Delete a cloud function | 26 | Pick it and confirm. **Cannot be undone** |
| Delete a secret | 32 | Pick the name and confirm. **Cannot be undone** |
| Save the database to a file | 16 | Choose "table structure only" or "data only". Needs Docker |
| Make a types file | 33 | One click saves it |

![Screen for picking a function to delete. The target project name and three function names are shown as cards (example values).](docs/images/10-pick.png)

- The confirmation dialog and its button name **which project** it is.
- Files are saved to the `supabase-exports` folder inside the work folder. That folder is set up so Git does not upload it. If saving fails, the half-written file is deleted.
- **A data file may contain personal information.** Do not send it to others.

![Screen after saving data to a file. It shows the saved file location, a personal-information warning and an open-folder button (example values).](docs/images/11-saved.png)

### 10-5. Run it on your computer (needs Docker)

Open **[내 컴퓨터에서 돌려 보기]** (run on my computer) on the home screen.

| Button | What it does | Data |
|---|---|---|
| 이 폴더 준비하기 (prepare this folder) | Creates the `supabase` settings in the work folder | Existing files are kept |
| 로컬 켜기 (start local) | Starts local Supabase. Takes a few minutes the first time | Kept |
| 상태 보기 (status) | Shows addresses and keys | Kept |
| 로컬 끄기 (stop local) | Stops it | **Kept** |
| 데이터까지 삭제 (delete data too) | Stops and empties the local database. The dialog names the folder | **Deleted, cannot be undone** |

When it is running, the progress text shows the **Studio** (local admin screen) address, by default `http://localhost:54323`.

![Screen after checking status. A success notice is above the English progress text (example output).](docs/images/06-result.png)

### 10-6. All 41 features

Click **[41개 기능 모두 보기]** (show all 41 features). "이 창" (this window) runs inside the window; "검은 창" (black window) opens a black window at that number.

![All-features screen. 41 items grouped by category with one-line descriptions, and a caution tag on risky ones.](docs/images/04-all-41.png)

Items tagged **주의** (caution) go through a confirmation dialog.

- Items that change the cloud (12, 13, 24, 26, 31, 32, 39): the target project name is shown. With no linked project there is no run button.
- Item 13: the files to be uploaded are listed first. With nothing to upload there is no run button.
- Items that change your computer (14, 21): the target folder is shown.
- If the project or folder changes in another window while the dialog is open, nothing runs and you are told.

![Confirmation dialog for item 13 with the target project name, two files to upload, and cancel and proceed buttons (example values).](docs/images/09-confirm.png)

> ⚠️ **The black-window menu behaves differently.** The kit asks again only for item 2 (log out), 6 (prepare folder), 13, 14, 21, 26, the data delete in item 10, and, in item 41, commands that look hard to undo (`delete`, `reset`, `unlink`, `destroy`, `push`, `deploy`, `unset`, `remove`, `squash`, `repair`, `truncate`, `activate`, `--no-backup`, `rm`, `down`, `drop`, `query`, `secrets set`).
> **Items 12, 21, 24, 31, 32 and 39 run without the kit's confirmation once you enter the number and values** (the CLI may still ask).
> **Item 35 (upload to storage) asks for no confirmation in either the window or the black window.**

### 10-7. Update

| What | How |
|---|---|
| Supabase CLI | **4. 최신으로 업데이트** (update to latest) in all features (`scoop update supabase`) |
| This kit | Unzip the new ZIP into a new folder. If you worked in the kit folder, **copy the old folder's `supabase` folder and your own files (`.env`, your code and so on)** into the new one. If you chose a separate work folder, that choice carries over. Do not delete the old folder before you have checked |

### 10-8. Uninstall

1. Click **[제거]** (uninstall) at the bottom of the home screen.
2. Choose what else to delete. Even with nothing chosen it stops local Supabase and removes the CLI and the Supabase list. A globally installed npm supabase is removed too.
3. Click **[제거 시작]** (start uninstall). "제거를 마쳤어요" (uninstall finished) means done.

![Uninstall screen. The boxes for deleting local database data, login info and npx cache are all unchecked.](docs/images/07-uninstall.png)

| Item | Uninstall in the window | Uninstall in the black window |
|---|---|---|
| Supabase CLI and Supabase list | Removed | Removed |
| Local Supabase of the work folder project | Stopped | Stopped |
| Globally installed npm supabase | Removed | Removed |
| Local database data of the work folder project | **Kept by default**, deleted if you choose | **Deleted**. If Docker is off it stays without any notice |
| Login info and `%USERPROFILE%\.supabase` | If chosen, logs out and deletes the folder | Only the folder is deleted, if you answer yes. **The login info in Credential Manager stays** |
| Scoop, Git, Docker, your project files, the saved work folder choice | Kept | Kept |
| Cloud database | Not touched | Not touched |

> ⚠️ **If you uninstall from the black window, first run item 2 (log out) and turn Docker on.** This matters most on a PC you share or hand over.
> Local Supabase started from another folder is not stopped, so stop it in that folder first.

## 11. How it works

1. Double-clicking a `.bat` file makes PowerShell run `lib\dash_launch.ps1`.
2. It looks for Edge (then Chrome). If neither exists, it falls back to the black window.
3. It starts a small server that only your own computer can reach (`127.0.0.1`, random port).
4. An app-style browser window with a temporary profile opens.
5. When you press a button, the server runs a `supabase` command or a `.bat` file and shows the result in the window.
6. Closing the window stops the server and deletes the temporary folder. If a task is running, this happens after the task ends.

The window runs **one task at a time**. If one is already running, it asks whether to stop it, and it opens no new black window meanwhile.
Risky actions send the work folder and project shown on screen, and do not run if either changed. Cloud commands add `--remote=<ID>` so they go only to that project.
Installation is detected with `supabase --version`, login with Windows Credential Manager and the `.supabase\access-token` file, a prepared folder with the `supabase\config.*` file, and the linked project from the work folder's `supabase\.temp` record.
These are **estimates for display**. For example, an expired login token may still show as logged in.

## 12. Commands

In the "Where" column, **Window** runs inside the window and **Black** runs in a new black window. You do not need to type anything.

| No. | Menu | Command | Where | Caution |
|:--:|---|---|:--:|:--:|
| 1 | Log in | `supabase login` | Black | |
| 2 | Log out | `supabase logout --yes` | Black | |
| 3 | Show version | `supabase --version` | Black | |
| 4 | Update to latest | `scoop update supabase` | Black | |
| 5 | All service versions | `supabase services` | Black | |
| 6 | Prepare this folder | `supabase init` | Window | |
| 7 | Link a cloud project | `supabase link --project-ref <ID>` | Window | |
| 8 | Start from a template | `supabase bootstrap` | Black | |
| 9 | Start local | `supabase start` | Window | |
| 10 | Stop local | `supabase stop` (the black window also offers `--no-backup`) | Window | |
| 11 | Local status | `supabase status` | Window | |
| 12 | Pull the database structure | `supabase db pull --remote` | Black | ⚠️ |
| 13 | Apply database changes to the cloud | `supabase db push --remote` | Black | ⚠️ |
| 14 | Reset local database | `supabase db reset` | Black | ⚠️ |
| 15 | Show changes | `supabase db diff` (with a name, `-f <name>`) | Black | |
| 16 | Export the database to a file | `supabase db dump --remote=<ID> -f <file>` (data only: `--data-only`) | Window | |
| 17 | Check for problems | `supabase db lint` | Black | |
| 18 | New migration | `supabase migration new <name>` | Black | |
| 19 | List migrations | `supabase migration list --remote` | Black | |
| 20 | Apply new changes to my local database | `supabase migration up` | Black | |
| 21 | Squash migrations | `supabase migration squash` | Black | ⚠️ |
| 22 | New function | `supabase functions new <name>` | Black | |
| 23 | Run functions on my computer | `supabase functions serve` | Black | |
| 24 | Deploy functions to the cloud | `supabase functions deploy [name]` | Window | ⚠️ |
| 25 | List functions | `supabase functions list` | Black | |
| 26 | Delete a function | `supabase functions delete <name>` | Window | ⚠️ |
| 27 | List projects | `supabase projects list` | Black | |
| 28 | List organizations | `supabase orgs list` | Black | |
| 29 | Show API keys | `supabase projects api-keys --remote=<ID>` | Black | |
| 30 | List secrets | `supabase secrets list` | Black | |
| 31 | Set a secret | `supabase secrets set NAME=value` | Black | ⚠️ |
| 32 | Delete a secret | `supabase secrets unset <name>` | Window | ⚠️ |
| 33 | Generate types (TypeScript) | `supabase gen types typescript --remote=<ID>`, saved to a file | Window | |
| 34 | List storage files | `supabase storage ls <path> --remote --experimental` | Black | |
| 35 | Upload to storage | `supabase storage cp <file> <path> --remote --experimental` | Black | |
| 36 | Download from storage | `supabase storage cp <path> <file> --remote --experimental` | Black | |
| 37 | Statistics report | `supabase inspect report --remote` | Black | |
| 38 | Manage SSO | `supabase sso list`, `supabase sso info` | Black | |
| 39 | Manage domains | `supabase domains get`, `create`, `activate` | Black | ⚠️ |
| 40 | Full help | `supabase --help` | Black | |
| 41 | Type a command | `supabase <what you type>` | Black | Your own responsibility |

Items 16, 24, 26 and 32 can also be done with [검은 창에서 직접 하기] (do it in the black window). When the window runs them for you, you have already confirmed on screen, so it adds `--yes`.

- With CLI 3.x, `db` and `storage` commands run on **your computer** unless you name a target. The kit's cloud menus add `--remote`, and actions started from the window use `--remote=<ID>` to pick the project shown on screen. In item 41 you must add it yourself.
- ⚠️ marks items that open a confirmation dialog in the window. For whether the black window asks, see [10-6](#10-6-all-41-features).
- `<ID>` is the Project ID and `<name>` is a name you choose. Do not type the `< >` marks.
- Some cloud features (SSO, custom domains and others) may require a paid Supabase plan.

## 13. Workflow

### Install and run flow

The order from downloading the files to seeing the first window.

```mermaid
flowchart TD
    A["Download ZIP"] --> B["Extract"]
    B --> C["Double-click the start file"]
    C --> D{"Is Edge or Chrome present"}
    D -->|"Yes"| E["Window (dashboard) opens"]
    D -->|"No"| F["Black window menu opens"]
    E --> G["Install"]
    F --> G
```

| Order | Content |
|:--:|---|
| 1 | Download the ZIP and extract it |
| 2 | Double-click `시작하기.bat` |
| 3 | With Edge or Chrome you get the window, otherwise the black window menu |
| 4 | Either way, install first |

### Order of work

What to do after installation. There is a cloud-only path and a local path.

```mermaid
flowchart TD
    INSTALL["Install"] --> LOGIN["Log in"]
    LOGIN --> CHOICE{"Where do you work"}
    CHOICE -->|"Cloud project"| LINK["Link project"]
    CHOICE -->|"My computer"| INIT["Prepare this folder"]
    INIT --> START["Start local, needs Docker"]
    START --> BUILD["Build and test"]
    LINK --> WORK["Pick what to do"]
    BUILD --> CONFIRM{"Apply to the cloud"}
    WORK --> CONFIRM
    CONFIRM -->|"Proceed after checking"| PUSH["Push or deploy"]
    CONFIRM -->|"Not yet"| STOP["Stop local"]
```

| Path | Order |
|---|---|
| Cloud project | Install, log in, link project, pick what to do |
| My computer | Install, log in, prepare this folder, start local, build and test |
| Finish | After checking, push to the cloud (item 13) or deploy (item 24). If not yet, stop local |

For local-only work you can skip logging in and click [이 폴더 준비하기] (prepare this folder) and [로컬 켜기] (start local). To apply to the cloud you must link first.

> **If a diagram shows up as code:** your viewer does not support Mermaid diagrams. Open this file on GitHub, which according to the
> [official GitHub guide](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams) shows them as diagrams.
> The table below each diagram has the same information.

## 14. Architecture

How the parts of the kit connect. The server runs only inside your computer.

```mermaid
flowchart TB
    USER["User"]
    subgraph KIT["Kit folder"]
        BAT["4 bat files"]
        LAUNCH["dash_launch.ps1"]
        SERVER["dash_server.ps1"]
        SCRIPTS["INSTALL, RUN, UNINSTALL"]
    end
    subgraph PC["Tools on your computer"]
        WINDOW["Edge or Chrome window"]
        CLI["Supabase CLI"]
        DOCKER["Docker Desktop"]
        FOLDER["Work folder"]
    end
    subgraph NET["Internet"]
        CLOUD["Supabase servers"]
        SOURCE["Scoop and GitHub"]
    end
    USER --> BAT
    BAT --> LAUNCH
    LAUNCH --> SERVER
    SERVER --> WINDOW
    USER --> WINDOW
    WINDOW --> SERVER
    SERVER --> CLI
    SERVER --> SCRIPTS
    SCRIPTS --> CLI
    SCRIPTS --> SOURCE
    CLI --> DOCKER
    CLI --> CLOUD
    CLI --> FOLDER
```

| Part | File | Role |
|---|---|---|
| Entry | `시작하기.bat`, `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat` | Files you double-click |
| Window starter | `lib\dash_launch.ps1` | Finds a browser and starts the server |
| Server | `lib\dash_server.ps1`, `lib\dash_core.ps1` | Receives button requests and runs them |
| Screen | `lib\dashboard.html` | What the window shows (part of the program) |
| Black window menu | `lib\start.ps1` | Korean number menu |
| Tools | Supabase CLI, Docker Desktop | The programs that do the real work |
| Work folder | The kit folder or the folder you chose | Where the CLI runs and the `supabase` folder lives |

### When you press a button

The messages exchanged when you press [로컬 켜기] (start local).

```mermaid
sequenceDiagram
    participant U as User
    participant W as Window
    participant S as Server
    participant D as Docker
    participant C as Supabase CLI
    U->>W: Press start local
    W->>S: Ask for Docker state
    S->>D: docker info
    D-->>S: On or off
    opt When it is off
        W->>S: Ask to start Docker
        S->>D: Launch Docker Desktop
    end
    W->>S: Ask to run
    S->>C: supabase start
    loop Until finished
        W->>S: Ask for progress
        S-->>W: New progress text
    end
    C-->>S: Exit result
    W-->>U: Success or failure notice
```

| Order | Content |
|:--:|---|
| 1 | The window asks the server for the Docker state |
| 2 | If it is off, the server launches Docker Desktop and the window checks for up to 3 minutes until it is on |
| 3 | The server runs `supabase start` |
| 4 | The window repeatedly fetches and shows the progress |
| 5 | When finished it reports success or failure |

## 15. Security and data flow

What information is stored where and where it goes.

```mermaid
flowchart LR
    YOU["Your input"] --> KITWIN["Kit window and black window"]
    KITWIN --> CLIT["Supabase CLI"]
    CLIT --> TOKEN["Login token: stored on your computer"]
    CLIT --> REMOTE["Supabase servers"]
    CLIT --> LOCALDB["Local DB: Docker"]
    KITWIN --> TEMP["Progress log: temporary folder"]
```

| Information | Where it is stored | Where it is sent | How to remove |
|---|---|---|---|
| Login token | Windows Credential Manager or `%USERPROFILE%\.supabase` | Supabase servers | Log out (item 2), or choose to delete login info when uninstalling **in the window** |
| Edge Functions secrets | The kit does not store them | Supabase servers | Item 32 |
| Database password | The kit does not store it | Typed into the CLI in the black window | Whether the CLI stores it follows the CLI |
| Local database data | Docker volumes | The structure is sent when you push (item 13) | [데이터까지 삭제] (delete data too) |
| Saved database and type files | `supabase-exports` in the work folder | Not sent | Delete them yourself |
| Work folder choice | `%LOCALAPPDATA%\SoDamSupabaseKit` | Not sent | [키트 폴더로 되돌리기] (back to the kit folder) |
| Window progress log | `%TEMP%\sodam-supabase-kit-…` | Not sent | Deleted when the window closes (after the task ends, if one is running) |

### Protections built into the kit

- The server accepts requests only on `127.0.0.1` (inside your computer). The port is random on every run.
- A new secret token is made on every run and requests without it are refused. The Host address is checked too.
- A rule (CSP) stops the screen from loading outside content.
- Risky actions run only if the folder and project shown on screen are unchanged.
- A same-named file such as `supabase.bat` or `scoop.cmd` in the kit folder or the work folder is not run in place of the real program.
- Removing the download block applies **only to the kit's files**, and runs automatically when you open the window or the `시작하기.bat` menu.
- In the window, **caution** items go through a confirmation dialog. For the black-window menu and item 35, see the [exceptions in 10-6](#10-6-all-41-features).
- The kit's code sends no information to the developer. However, the Supabase CLI's usage statistics and the browser's own communication follow each company's policy.

### What you should watch out for

- **Screen sharing:** [로컬 켜기] (start local), [상태 보기] (status) and item 29 (API keys) show keys on screen. Item 31 shows the secret you type.
- Treat the `service_role` key and secret keys like passwords. Do not paste them into web page code or chats.
- `.env` files and the `supabase` folder are excluded by this kit's `.gitignore`. Check for secrets when you upload to your own repository.
- Before pushing to the cloud, check **that the linked project is the right one** and back up important data.
- These protections do not prevent every risk. No separate security audit was done.

## 16. Troubleshooting

First try **[문제 해결]** (Troubleshoot) in the window. In the black window it is item **9** of `시작하기.bat`.
When something run from the window fails, it explains common causes in Korean and keeps the English original folded ([원문 복사], copy the original, copies it).

![Troubleshooting screen. Scoop, Supabase CLI, login, Docker and project are each shown as normal.](docs/images/08-help.png)

| What you see | Cause | What to do |
|---|---|---|
| Blue "Windows protected your PC" warning | File downloaded from the internet | Click **More info**, then **Run anyway**. First check that you got it from the official repository |
| A black window instead of the window | No Edge or Chrome, or the window failed to start | You can use it as is. Install Edge or Chrome if you want the window |
| "압축을 먼저 풀어 주세요" (extract first) | The `lib` folder was not found | Extract the ZIP and run from that folder |
| "연결이 끊겼어요" (connection lost) | The helper server ended | Close the window and double-click again |
| "진행 중인 작업이 있어요" (a task is running) | An earlier task is still running | Wait, or click [작업 중지] (stop task) |
| Shows "not installed" after installing | The new location is not read yet | Close the window and run again |
| "Docker가 아직 준비되지 않았어요" (Docker not ready) | It did not start within 3 minutes | Check the Docker Desktop window and press again |
| `Cannot connect to the Docker daemon` | Docker is off | Start Docker Desktop. Cloud-only work does not need Docker |
| `Cannot find project ref` | Not linked | Use [프로젝트 연결] (link project) first |
| "고른 작업 폴더를 찾을 수 없어요" (work folder not found) | The folder was moved or deleted, or a USB drive was removed | Put it back, or choose again with [작업 폴더 다시 고르기] |
| "연결된 프로젝트나 작업 폴더가 바뀌었어요" (project or folder changed) | It changed in another window while the screen was open | Check the target on screen and press again |
| Linking fails | The database password may be needed | [검은 창에서 연결하기] (link in the black window) |
| `port is already allocated` | Another program or project uses the same port | Stop the other local Supabase or change the port in `config.jsonc` |
| `network`, `timeout`, `dial tcp` | Internet or firewall problem | Check the connection. On a company network ask the administrator |
| Version unchanged after update | Already latest, or the update failed | See "When update does not work" below |
| "로그아웃하지 못했어요" (could not log out) | Deleting the token failed | Check the `supabase` entry in Windows Credential Manager |
| Uninstalling in the window stops with "로컬 DB 데이터를 지우지 못해 제거를 멈췄어요" (local DB data could not be deleted) | Docker is off | Start Docker and retry, or uninstall without deleting data |
| Uninstall says "Supabase CLI가 아직 남아 있어요" (the CLI is still there) | It was running and could not be removed, or was also installed another way | Close every window using Supabase and uninstall again. If it remains, remove it the way you installed it |

Turning off antivirus or the firewall is not recommended. If needed, ask your administrator for an exception.

### When update does not work

1. **You see `Your local changes to the following files would be overwritten by merge`**: modified files in a Scoop list folder stop new lists from downloading. It may then report an old version as "latest". Run these two lines in order, then update again. `stash` keeps the changes instead of deleting them. If the message names a folder other than `main`, use that name.
   ```bat
   git -C "%USERPROFILE%\scoop\buckets\main" stash
   scoop update
   ```
2. **`scoop list` does not show supabase**: check that `root_path` in `%USERPROFILE%\.config\scoop\config.json` points to your real Scoop folder. Copy the file before editing it.
3. **Supabase is running in another window**: close them all and retry.

If it still fails, report it in [Issues](https://github.com/sodam-ai/Supabase-CLI_One-Click_Kit/issues). **Remove keys, tokens, passwords and Project IDs** before posting.

## 17. FAQ

<details>
<summary>Does it cost money?</summary>

The kit is free (Apache-2.0). The Supabase service has a free plan and paid plans above it. Docker Desktop may require payment depending on the size and type of your organization ([section 21](#21-legal-copyright-license-and-commercial-use)).

</details>

<details>
<summary>Can I use it without Docker?</summary>

Yes. Linking a cloud project, deploying and deleting functions and working with secrets mostly work without Docker. Features that run on your computer, such as starting local, and saving the database to a file need Docker. Database pull and compare commands may need Docker too.

</details>

<details>
<summary>Does it work on Mac or Linux?</summary>

No, it is Windows only. For other systems follow the [official Supabase guide](https://supabase.com/docs/guides/local-development/cli/getting-started).

</details>

<details>
<summary>Does closing the window stop local Supabase?</summary>

No. A started local Supabase keeps running in Docker. Click [로컬 끄기] (stop local) to stop it.

</details>

<details>
<summary>Does deleting the kit folder uninstall everything?</summary>

No. The Supabase CLI and login info remain. Run [제거] (uninstall) first. To delete login info too, you must choose [로그인 정보 삭제] (delete login info). The `supabase` folder, `.env` and files you made inside are your own work, so move them before deleting.

</details>

<details>
<summary>How do I use several projects?</summary>

Keep one folder per project and switch with **[폴더 바꾸기]** (change folder). Each folder remembers its own linked project. Do not copy one folder's `supabase` folder into another as it is, because both folders may then share the same local data. To run two local stacks at once you must set different ports.

</details>

<details>
<summary>Can the window be switched to English?</summary>

Not yet. The window is Korean. In the black window, `INSTALL`, `RUN` and `UNINSTALL` show English and Korean together.

</details>

<details>
<summary>Does it work without the internet?</summary>

Installing, updating, logging in and cloud actions need the internet. Local Supabase may start offline once the needed images have been downloaded, but this was not tested with the kit.

</details>

---

## 18. Test, build and deploy

This section is for **developers and administrators**. General users do not need it.

### Build

There is no build step. The files run as they are. There is no package file (`package.json`) or CI configuration.

### Tests

Run these in the kit folder. The tests use temporary folders and **fake `supabase` and `docker`** programs, so they do not contact a real account or cloud data.

```bat
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\core.tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\bat.tests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tasks\tests\server.tests.ps1
```

| Test | What it checks | Result on 2026-12-28 |
|---|---|---|
| `core.tests.ps1` | State detection, menu list, work folder, run conditions | 172 passed |
| `bat.tests.ps1` | Behavior of the bat files | 159 passed |
| `server.tests.ps1` | Window server requests and blocking | 107 passed |
| `ui-server.ps1` + `ui-check.js` | Screen behavior (needs Playwright) | 107 passed |

For the screen test, start the server with `tasks\tests\ui-server.ps1 -UrlFile <file>`, open the address written in that file with Playwright, then run `tasks\tests\ui-check.js`.

**Not tested:** a real Docker local database; login, link, push, deploy, delete and file export with a real account; a first installation on a new PC; the reaction of SmartScreen and antivirus software; and watching first-time users.

### Deploy

| What | How |
|---|---|
| Apply your app's database structure | Item 13 (`supabase db push --remote`) |
| Deploy your app's functions | Item 24 (`supabase functions deploy`) |
| Distribute the kit itself | Source ZIP of the GitHub repository. There is no separate installer |

### When editing files (contributors)

| File | Encoding and line endings |
|---|---|
| `INSTALL.bat`, `RUN.bat`, `UNINSTALL.bat` | CP949, CRLF |
| `시작하기.bat` | UTF-8 (no BOM), CRLF |
| `.ps1` | UTF-8 (BOM), CRLF |
| `.md` | UTF-8, LF |

`generate_supabase_bat.py` is the generator script of the first version. It is not the source of the current `.bat` files and is not used.

## 19. Files and documents

```text
Supabase-CLI_One-Click_Kit/
├─ 시작하기.bat          start here
├─ INSTALL.bat
├─ RUN.bat
├─ UNINSTALL.bat
├─ lib/                  code of the window and black window
│  ├─ dash_launch.ps1
│  ├─ dash_server.ps1
│  ├─ dash_core.ps1
│  ├─ dashboard.html
│  └─ start.ps1
├─ docs/
│  ├─ images/            screenshots used in the README
│  └─ superpowers/       design and plan documents (development)
├─ tasks/tests/          automated tests
├─ supabase/             appears after [prepare this folder] (your own work)
├─ supabase-exports/     results of [export the database] (your own work)
├─ README.md, README.en.md
├─ 왕초보가이드.md, GUIDE.en.md
└─ LICENSE, NOTICE
```

| Document | Content | Note |
|---|---|---|
| [README.md](README.md) | Full manual (Korean) | Same content |
| [README.en.md](README.en.md) | Full manual (English) | This document |
| [왕초보가이드.md](왕초보가이드.md) | Step-by-step guide (Korean) | For first-time users. The [설명서] (guide) button in the window opens this file |
| [GUIDE.en.md](GUIDE.en.md) | Step-by-step guide (English) | For first-time users |
| [LICENSE](LICENSE), [NOTICE](NOTICE) | License and notices | |

> The 4 PDF files in the repository are print versions of the 4 manuals above (2026-12-28). If they differ, the Markdown files are the reference.

## 20. Update summary

Based on the Git history. Click a title to expand it.

<details>
<summary><b>After v1.3.0, not yet released</b> (2026-12-28)</summary>

- Fixed problems found in a pre-release check. They are on `main`, not in the v1.3.0 `.7z`
  - A same-named file lying in the kit folder could run instead of the real program
  - With `!` in the folder name, commands could run outside the kit folder
  - Black-window item 21 (squash migrations) merged files without asking (it now asks Y/N)
  - Sending a command name in capitals to the window server skipped the confirmation
  - The online push preview missed some file names
  - A leftover `SUPABASE_WORKDIR` setting on the PC made the window work in a different folder
  - Answering No to an English question only showed "failed"

</details>

<details>
<summary><b>v1.3.0</b> (2026-12-28)</summary>

- The home screen now goes install, log in, link project; local (Docker) features moved into a folding panel
- You can choose your app folder as the **work folder**
- Deploying functions, deleting functions and secrets, and saving the database and types to files are picked from a list in the window
- Actions that change the cloud show the target project; item 13 first lists the files it will upload
- Failures are explained in Korean; added a [walkthrough] screen and a one-line description per item
- Renamed menu items to plainer names (for example, "new project" is now "prepare this folder")
- Fixed problems found in review
  - Deploying from the window failed with the real CLI ("confirmation required")
  - A confirmed action could run after the target changed, and file export could save a different project from the one shown
  - In item 41, a command after `&` ran before the confirmation (more commands are now confirmed)
  - Removed Docker cleanup advice that could delete other work's data, and advice to turn antivirus off
  - The black window said "finished" even when something failed or was cancelled

</details>

<details>
<summary><b>v1.2.0</b> (2026-12-25)</summary>

- Double-clicking a `.bat` file opens a window (dashboard)
- Fewer typed confirmations; replaced with button confirmations
- Added automated tests and design documents for the window
- Fixed problems found during review
  - Quote handling in typed values; over-long secrets are not stored
  - Failed logout and failed settings-folder deletion are now reported
  - The uninstall notice now lists local database data correctly
  - Removing the download block applies only to kit files
  - Double button presses and connection failures are handled
  - The `supabase` folder and `.env` files are excluded from Git
- Rewrote the README and beginner guides around the window, added screenshots and diagrams, and rebuilt the PDFs

</details>

<details>
<summary><b>v1.1.0</b> (2026-11-30)</summary>

- Supabase CLI 3.x support: added `--remote` to cloud menus; changed API key, type generation and statistics commands
- The update menu reports completion only after checking that the version changed
- Fixed installation stopping on PCs without Scoop, and successful installation ending as failure
- Fixed 16 input menus that did not run
- Added the Korean start screen `시작하기.bat` (2026-06-19)
- Added confirmation for `db push`; logout switched to the official command (2026-06-19)
- Added beginner guides, PDFs and `NOTICE` (2026-06-19)
- **License changed from MIT to Apache-2.0** (2026-06-19)

</details>

<details>
<summary><b>v1.0.0</b> (2026-04-25)</summary>

- First release: install, feature menu and uninstall `.bat` files
- The license file at that time was MIT

</details>

## 21. Legal, copyright, license and commercial use

> This section is a **summary for reference**. It is not legal advice and carries no guarantee of legal effect. You are responsible for your use.
> If you use or redistribute it in a company or public institution, read the original texts and consult a lawyer if needed.

### License of this kit

- **[Apache License 2.0](LICENSE)**, Copyright 2026 **SoDam AI Studio**
- Scope: the code, documents and screenshots in this repository. The third-party tools below are not included.
- You may: use it for personal and commercial purposes, modify it and redistribute it
- You must: keep a copy of the license and the copyright notice, include the [NOTICE](NOTICE) content, and mark modified files
- It grants no trademark rights. It is provided "as is" without warranty

### Third-party tools and services

The kit does **not bundle or redistribute** the programs below. They are downloaded from official sources to your computer, or the already installed ones are used. Each has its own terms.

| Item | License or terms | Commercial use |
|---|---|---|
| [Supabase CLI](https://github.com/supabase/cli) (© Supabase, Inc. and contributors) | MIT | Allowed |
| [Scoop](https://github.com/ScoopInstaller/Scoop) | Unlicense or MIT | Allowed |
| [Git](https://git-scm.com) | GPL-2.0 | Allowed as a tool. Redistribution carries GPL obligations |
| [Docker Desktop](https://docs.docker.com/subscription/desktop-license/) | Docker subscription agreement (not open source) | **Conditions apply, see below** |
| [Node.js](https://github.com/nodejs/node/blob/main/LICENSE) (optional) | MIT-style, with separate licenses for bundled components | Allowed |
| Microsoft Edge | Microsoft's terms of use (the original text was not checked for this document) | Check the original |
| [Google Chrome](https://www.google.com/chrome/terms/) | Google's terms of service | Check the original |
| [Supabase service](https://supabase.com/terms) | Terms of service and pricing plans | Per plan and terms |

### Commercial use of Docker Desktop

Docker Desktop is free for personal use, education, non-commercial open source, and small businesses with **fewer than 250 employees and less than US $10 million in annual revenue**.
**Larger organizations (250 or more employees, or US $10 million or more in annual revenue) and government entities need a paid subscription.**
Check the current terms in the [official agreement](https://docs.docker.com/subscription/desktop-license/) (checked 2026-12-25). Docker is optional, so this does not apply if you do not use local features.

### Personal data

- The kit has no server that collects user information.
- Data you store in Supabase is covered by the [Supabase privacy policy](https://supabase.com/privacy).
- If you put other people's personal data in a database, complying with applicable privacy laws is your responsibility.

### Trademarks and unofficial notice

- "Supabase" is a trademark of Supabase, Inc. and "Docker" is a trademark of Docker, Inc. Other names belong to their owners.
- This kit is an **unofficial helper** and is not affiliated with, sponsored by, or endorsed by those companies.

### Limits of responsibility

Actions such as push, reset and delete cannot be undone and may cause data loss or charges. Check the target and back up before running them.
