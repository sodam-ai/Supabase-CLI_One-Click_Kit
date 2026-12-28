# Beginner's Guide — For First-Time Supabase Users

New to computers or programs? No problem. **Just click the big blue button in the window**, one step after another.
Read this once, top to bottom.

> Korean version: **`왕초보가이드.md`** / More tables and commands: **`README.en.md`**

The window is in Korean. This guide shows each button as it appears on screen, with its meaning in parentheses.

---

## 0. What is this?

- **Supabase**: an online service that lends you a *data store, login, and file storage* for a website or app.
- **CLI**: a program you control by typing commands.
- **This kit**: a **Korean button window** that runs those commands for you. Nothing to memorize.

> **No administrator rights needed.**

### Have these ready

- A **Windows 10 or 11** computer and an **internet connection**
- **Microsoft Edge** or **Chrome** (used to show the window. Without either, a black-window menu opens.)
- A **Supabase account** (only for online features. Sign up in 0-1 below.)
- (Optional) **Docker Desktop** — *only to run things on your own computer or to save the database to a file*. You do not need it at first.

---

## 0-1. Free sign-up (only for online features)

1. Open **supabase.com** in your browser.
2. Click **Start your project** (or Sign up) and register.
3. Click **New Project**, choose a name and password, pick a nearby region, and create it.
4. You do not need to remember the Project ID. You pick the project from a list in the window.
   - If you must type it: your project's **Settings → General → Reference ID** (20 lowercase letters)

> There is a free plan with limits (such as a 500MB database). Check supabase.com for current limits.

---

## 1. Getting started (most important)

1. **Unzip** the downloaded ZIP first. Do not put `%` or `!` in the folder name.
2. **Double-click `시작하기.bat`** (the start file) in the folder.
3. The **"Supabase 시작하기"** window opens. The **big blue button** is what to do now.

> **Blue "Windows protected your PC" warning?** Click **More info → Run anyway**.
> Windows asks this for files downloaded from the internet. Check that you downloaded from the right place first.

The **[따라 하기]** (walkthrough) button shows the order below with pictures.
You can also double-click `INSTALL.bat`, `RUN.bat` or `UNINSTALL.bat`. They open the install, all-features and uninstall screens directly.

---

## 2. The blue button, in order

| Step | Button | What it does |
|:--:|---|---|
| 1 | 설치하기 (install) | Installs the required programs |
| 2 | 로그인 하기 (검은 창) (log in, black window) | Connects your account |
| 3 | 내 프로젝트 연결하기 (link my project) | Links your cloud project |
| 4 | 할 수 있는 일 보기 (see what you can do) | Lets you pick a task |

### 2-1. Install

1. Click **[설치하기]**. Three items are listed: Scoop, Git, Supabase CLI.
2. Click **[설치 시작]** (start install). Clicking it means you agree to the install.
   - If Scoop is missing, your account's PowerShell execution policy changes to `RemoteSigned` and an installer is downloaded from `get.scoop.sh`.
3. It takes a few minutes. When **"설치를 마쳤어요"** (install finished) appears, click **[다음: 로그인 하기]** (next: log in).

> **Still "not installed" afterwards?** Close the window and double-click `시작하기.bat` again.

### 2-2. Log in

1. Click **[로그인 하기 (검은 창)]**. A **black window** opens.
2. Press **Enter** in the black window and your browser opens.
3. Paste the **verification code** shown in the browser into the black window and press **Enter**.
4. Back in the window, **"로그인 됨"** (logged in) means success.

> **Browser did not open?** Copy the address (`https://...`) shown in the black window into your browser's address bar.
> Treat login tokens and verification codes like passwords. Hide them when sharing your screen.

### 2-3. Link a project

1. Click **[내 프로젝트 연결하기]** (link my project).
2. Click your project in the list once.
3. **"연결했어요"** (connected) means you are done. The home screen shows **연결된 프로젝트: name** (linked project).

- If it fails because the project asks for a password, click **[검은 창에서 연결하기]** (link in the black window).
- No project yet? Create one on **[Supabase 사이트]** (Supabase site), then click **[다시 불러오기]** (reload).

### 2-4. Pick what to do

Click **[할 수 있는 일 보기]**. **자주 쓰는 것** (frequently used) is at the top. You pick from lists instead of typing names.

| You want to | Press |
|---|---|
| Upload your table changes to the cloud | **13. DB 변경을 온라인에 반영** (lists the files first) |
| Bring the cloud table structure to your computer | **12. DB 구조 가져오기** |
| Upload a function | **24. 함수를 온라인에 배포** (pick from a list) |
| Add a secret for a function | **31. 비밀값 설정** (black window) |
| Save the database to a file (backup) | **16. DB를 파일로 내보내기** (structure only or data only, needs Docker) |
| Make a types file | **33. 타입 만들기** |

Saved files appear in the `supabase-exports` folder. **[저장한 폴더 열기]** (open the folder) on the result screen shows them.
**A data file may contain customer names or contact details, so do not send it to others.**

---

## 3. If your app code is in another folder (work folder)

You can simply use the kit folder. Change it only when your app code is in **another folder**.

1. Click **[폴더 바꾸기]** (change folder) on the home screen.
2. Pick your app folder and press **OK**.

- The current work folder is shown at the top right of the window.
- **Each folder remembers its own linked project.** After changing folders you may need to link again.
- **[키트 폴더로 되돌리기]** (back to the kit folder) restores it.
- If the chosen folder disappears (moved, or a USB drive removed), the kit stops instead of running somewhere else.
- A whole drive (`C:\`), network folders and anything inside Windows or Program Files cannot be chosen.

---

## 4. Run it on your computer (optional, needs Docker)

1. Open **[내 컴퓨터에서 돌려 보기]** (run on my computer) on the home screen.
2. Click **[이 폴더 준비하기]** (prepare this folder). A `supabase` folder appears in the work folder.
3. Click **[로컬 켜기]** (start local).
   - If Docker is off, the kit starts it.
   - If it is not installed, you see **"Docker Desktop이 필요해요"** (Docker Desktop is needed) and can open the download page.
4. The first time takes a few minutes. The addresses appear in the progress text.
   - **Studio (admin screen)**: usually `http://localhost:54323`
   - **API address**: usually `http://localhost:54321`

| Button | What it does | Your local data |
|---|---|---|
| 상태 보기 (status) | Shows addresses and keys | Kept |
| 로컬 끄기 (stop local) | Stops it | **Kept** |
| 데이터까지 삭제 (delete data too) | Stops and empties the local database | **Deleted. Cannot be undone** |

---

## 5. Other features and using the window

- **[41개 기능 모두 보기]** (show all 41): every feature. "이 창" (this window) runs inside the window, "검은 창" (black window) opens a black window. Each item has a one-line description.
- Tasks run **one at a time**.
- **[중지]** (stop) cuts the running task off, so it may be only partly done.
- A task keeps running if you close the window. A reopened window cannot show its progress, though.
  If you see "진행 중인 작업이 있어요" (a task is already running), wait a while and try again unless it is urgent.
- When something fails, common causes are explained **in Korean**. The English original is folded, and **[원문 복사]** (copy original) copies it.

---

## 6. Common problems

> When stuck, click **[문제 해결]** (troubleshoot) first. It shows the state of Scoop, Supabase CLI, login, project link and Docker.

| Situation | What to do |
|---|---|
| Double-click opens a black-window menu | Edge or Chrome is missing, or the window could not open. You can keep using the number menu |
| Blue "Windows protected your PC" warning | **More info → Run anyway**, or **[다운로드 차단 풀기]** (remove download block) in troubleshooting |
| "Not installed" after installing | Close the window and run again |
| Browser does not open at login | See 2-2 |
| "Docker가 아직 준비되지 않았어요" (Docker not ready) | Check the Docker Desktop window and press again |
| `Cannot find project ref` or similar | Do **[프로젝트 연결]** (link project) first |
| "고른 작업 폴더를 찾을 수 없어요" (work folder not found) | Put the folder back, or **[작업 폴더 다시 고르기]** (choose again) |
| "연결된 프로젝트나 작업 폴더가 바뀌었어요" (project or folder changed) | It changed in another window. Check the target on screen and press again |
| `network`, `timeout`, `dial tcp` | Check the internet and retry later. On a work PC, ask your IT staff |
| "연결이 끊겼어요" (connection lost) | Close the window and double-click the file again |

**Copy error text** so you can show it exactly when asking for help. Make sure no secret key is in it before you share it.

---

## 7. The black-window menu (when no window can open)

If the window cannot open, `시작하기.bat` shows a Korean number menu (0–9). Follow the hint at the top such as **`>>> 먼저 [1]`** (press 1 first).
To use the black window on purpose, type `cmd` in the kit folder's address bar, press Enter, then type `시작하기.bat --classic`.
The black-window menu also runs in the work folder you chose in the window.

---

## 8. When you want to remove it

1. Click **[제거]** (uninstall) at the bottom of the home screen.
2. Choose what else to delete. **Everything is unchecked at first.**
3. Click **[제거 시작]** (start uninstall). **"제거를 마쳤어요"** (uninstall finished) means done.

- **Removed**: Supabase CLI, the Supabase list, and a globally installed npm supabase if present
- **Kept**: Scoop, Git, Docker, your project files, your cloud database
- **Local database data**: in the window it is **kept by default** and deleted only if you check "로컬 DB 데이터 삭제".

> ⚠️ **Uninstalling from the black window is different.** It deletes local database data (if Docker is off, the data stays without any notice),
> and the login info stays in Windows Credential Manager. On a PC you share or hand over, **log out first (item 2 of the 41)**.

---

## 9. Glossary

| Word | Plain meaning |
|---|---|
| **Work folder** | The folder of yours where commands run |
| **Migration** | The record of changes to a database structure |
| **Edge Function** | A small program placed online that runs when called |
| **Secret** | A **value to hide**, like a password or API key |
| **Schema** | The database blueprint |
| **SSO** | Company sign-in: log in once, enter many places |
| **Bucket** | A container for files |

---

## 10. Safety rules to remember

- 🔴 In the window, features marked **주의** (caution) open a confirmation dialog. **Check the target project name** before you press.
- 🔴 **The black-window menu asks less.** Items 12, 21, 24, 31, 32 and 39 run without the kit's confirmation once you enter the number and values.
- 🔴 **Item 35 (upload to storage) asks for no confirmation in either the window or the black window.**
- 💰 **Push to cloud (item 13)** changes your real online database. In the black-window menu you must also type uppercase `YES`.
- 🟠 **Custom command (item 41)**: `db` and `storage` commands run on **your own computer** unless you add `--remote`.
- 🟡 Never post tokens, passwords or secret keys in a screen share or a chat.

Have a great day!
