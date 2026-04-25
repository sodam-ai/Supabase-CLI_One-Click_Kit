# Supabase CLI - One-Click Kit (Windows)

> No coding knowledge required! Install and use the Supabase CLI on Windows with just a double-click.

**Made by:** SoDam AI Studio  
**Version:** v1.0.0  
**Platform:** Windows 10 / 11

---

## What is Supabase?

Supabase is a service that lets you easily create and manage a **database** for your app or website.
Features like user authentication, posts, and file storage are available for free.

This kit helps you install and use the Supabase **CLI (Command Line Interface)** on Windows — no terminal experience needed.

---

## Key Features

| File | Purpose |
|------|---------|
| `INSTALL.bat` | Automatically installs Supabase CLI (includes Scoop and Git) |
| `RUN.bat` | 41 features accessible through a numbered menu |
| `UNINSTALL.bat` | Safely removes Supabase CLI |

### RUN.bat Menu Features (41 items)

- **Account**: Login / Logout
- **Version**: Check version, update, view service versions
- **Project Setup**: Init new project, link to remote, bootstrap from template
- **Local Development**: Start/Stop/Status for local Supabase (requires Docker)
- **Database**: Pull, Push, Reset, Diff, Dump, Lint
- **Migrations**: New, List, Apply, Squash
- **Edge Functions**: New, Serve, Deploy, List, Delete
- **Projects & Orgs**: List projects, list orgs, show API keys
- **Secrets**: List, Set, Remove
- **Code Generation**: Generate TypeScript types
- **Storage**: List objects, Upload, Download
- **Inspect**: DB statistics report
- **SSO / Domains**: Manage SSO providers, manage custom domains
- **Other**: Full help, run custom command

---

## Installation Guide (Beginner-Friendly)

### Step 1: Download This Kit

Click **`Code` → `Download ZIP`** on the top right of this GitHub page, and extract it to any folder.

Or download `Supabase-CLI_One-Click_Kit.7z` from the Releases tab.

### Step 2: Run INSTALL.bat

1. Open the extracted folder and find **`INSTALL.bat`**.
2. **Double-click** it.
3. A black window (Command Prompt) will appear — follow the on-screen prompts and type `Y` or `N` as needed.
4. When you see `INSTALL COMPLETE!`, you're done.

> **First run** installs Scoop (a package manager) and Git automatically. An internet connection is required.

### Step 3: Use RUN.bat

1. **Double-click** `RUN.bat`.
2. A numbered menu will appear.
3. Type the number of the feature you want and press Enter.
4. Start with `1` to log in to your Supabase account.

---

## Environment Variables

No environment variable setup is required.  
Log in to your Supabase account via `RUN.bat → 1. Login`.  
(Your browser will open automatically, or you can paste an access token.)

---

## Local Development (Optional)

To use `RUN.bat → 9. Start Local Supabase`, you need **Docker Desktop**.

- Download: [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/)
- Make sure Docker Desktop is running before starting local Supabase.

---

## Folder Structure

```
Supabase-CLI/
├── INSTALL.bat              # Installer script
├── RUN.bat                  # Main menu (41 features)
├── UNINSTALL.bat            # Uninstaller script
├── generate_supabase_bat.py # Source generator for bat files
├── .gitignore
├── LICENSE
├── README.md                # Korean documentation
└── README.en.md             # This file (English)
```

---

## How to Uninstall

1. **Double-click** `UNINSTALL.bat`.
2. Type `Y` to safely remove only the Supabase CLI.
3. Scoop, Git, Docker, and your project files will NOT be removed.

---

## Important Notes

- **No admin rights needed**: This kit runs without Administrator privileges.
- **Internet required**: An internet connection is needed for installation and updates.
- **Token security**: Your Supabase access token is stored at `%USERPROFILE%\.supabase\access-token`. Do not share this file with others.
- **DB Push caution**: `13. DB Push` applies changes to your remote database. Use with care.
- **DB Reset caution**: `14. DB Reset` wipes your local database. All local data will be lost.
- **Docker required**: Local development features (items 9–11) require Docker Desktop to be running.

---

## FAQ

**Q: I get an error during installation.**  
A: Close the window and run `INSTALL.bat` again. After Scoop installs, a new terminal window may be needed.

**Q: It says `supabase` command not found.**  
A: Run `INSTALL.bat` first, then open a new window and run `RUN.bat`.

**Q: Local Supabase won't start.**  
A: Make sure Docker Desktop is installed and currently running.

---

## License

MIT License — see the [LICENSE](LICENSE) file for details.  
Copyright © 2026 SoDam AI Studio
