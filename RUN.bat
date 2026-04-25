@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Supabase CLI - Command Center

REM ============================================
REM   Supabase CLI - Command Center v2
REM   All features in one easy menu
REM ============================================

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
cd /d "%SCRIPT_DIR%"

REM === CHECK: Supabase CLI installed? ===
where supabase >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo   [ERROR] Supabase CLI is not installed!
    echo   Please run INSTALL.bat first.
    echo.
    pause
    exit /b 1
)

REM === Get version for display ===
set "SUPA_VER=unknown"
for /f "tokens=*" %%v in ('supabase --version 2^>nul') do set "SUPA_VER=%%v"

:MAIN_MENU
cls
echo.
echo ============================================
echo   Supabase CLI - Command Center
echo ============================================
echo   Version: !SUPA_VER!
echo   Folder : %SCRIPT_DIR%
echo ============================================
echo.
echo   --- Account ---
echo    1. Login
echo    2. Logout
echo.
echo   --- Version ---
echo    3. Show Version
echo    4. Update CLI (latest)
echo    5. Show All Service Versions
echo.
echo   --- Project Setup ---
echo    6. Init New Project
echo    7. Link to Remote Project
echo    8. Bootstrap from Template
echo.
echo   --- Local Development ---
echo    9. Start Local Supabase (Docker)
echo   10. Stop Local Supabase
echo   11. Show Local Status
echo.
echo   --- Database ---
echo   12. DB Pull (remote to local)
echo   13. DB Push (local to remote)
echo   14. DB Reset (reset local)
echo   15. DB Diff (show changes)
echo   16. DB Dump (export schema)
echo   17. DB Lint (check issues)
echo.
echo   --- Migrations ---
echo   18. Create New Migration
echo   19. List All Migrations
echo   20. Apply Pending Migrations
echo   21. Squash Migrations
echo.
echo   --- Edge Functions ---
echo   22. Create New Function
echo   23. Serve Functions Locally
echo   24. Deploy Function
echo   25. List All Functions
echo   26. Delete a Function
echo.
echo   --- Projects and Orgs ---
echo   27. List All Projects
echo   28. List All Organizations
echo   29. Show Project API Keys
echo.
echo   --- Secrets ---
echo   30. List Secrets
echo   31. Set a Secret
echo   32. Remove a Secret
echo.
echo   --- Code Generation ---
echo   33. Generate TypeScript Types
echo.
echo   --- Storage ---
echo   34. List Storage Objects
echo   35. Upload to Storage
echo   36. Download from Storage
echo.
echo   --- Inspect (DB Stats) ---
echo   37. Inspect DB Statistics Report
echo.
echo   --- SSO / Domains ---
echo   38. Manage SSO Providers
echo   39. Manage Custom Domains
echo.
echo   --- Other ---
echo   40. Show Full Help
echo   41. Run Custom Command
echo.
echo    0. Exit
echo.
echo ============================================
set "CHOICE="
set /p CHOICE=Pick a number (0-41): 

if "!CHOICE!"=="0" goto :EXIT_APP
if "!CHOICE!"=="1" goto :F_LOGIN
if "!CHOICE!"=="2" goto :F_LOGOUT
if "!CHOICE!"=="3" goto :F_VERSION
if "!CHOICE!"=="4" goto :F_UPDATE
if "!CHOICE!"=="5" goto :F_SERVICES
if "!CHOICE!"=="6" goto :F_INIT
if "!CHOICE!"=="7" goto :F_LINK
if "!CHOICE!"=="8" goto :F_BOOTSTRAP
if "!CHOICE!"=="9" goto :F_START
if "!CHOICE!"=="10" goto :F_STOP
if "!CHOICE!"=="11" goto :F_STATUS
if "!CHOICE!"=="12" goto :F_DB_PULL
if "!CHOICE!"=="13" goto :F_DB_PUSH
if "!CHOICE!"=="14" goto :F_DB_RESET
if "!CHOICE!"=="15" goto :F_DB_DIFF
if "!CHOICE!"=="16" goto :F_DB_DUMP
if "!CHOICE!"=="17" goto :F_DB_LINT
if "!CHOICE!"=="18" goto :F_MIG_NEW
if "!CHOICE!"=="19" goto :F_MIG_LIST
if "!CHOICE!"=="20" goto :F_MIG_UP
if "!CHOICE!"=="21" goto :F_MIG_SQUASH
if "!CHOICE!"=="22" goto :F_FUNC_NEW
if "!CHOICE!"=="23" goto :F_FUNC_SERVE
if "!CHOICE!"=="24" goto :F_FUNC_DEPLOY
if "!CHOICE!"=="25" goto :F_FUNC_LIST
if "!CHOICE!"=="26" goto :F_FUNC_DELETE
if "!CHOICE!"=="27" goto :F_PROJ_LIST
if "!CHOICE!"=="28" goto :F_ORG_LIST
if "!CHOICE!"=="29" goto :F_PROJ_KEYS
if "!CHOICE!"=="30" goto :F_SEC_LIST
if "!CHOICE!"=="31" goto :F_SEC_SET
if "!CHOICE!"=="32" goto :F_SEC_UNSET
if "!CHOICE!"=="33" goto :F_GEN_TYPES
if "!CHOICE!"=="34" goto :F_STORAGE_LS
if "!CHOICE!"=="35" goto :F_STORAGE_UP
if "!CHOICE!"=="36" goto :F_STORAGE_DOWN
if "!CHOICE!"=="37" goto :F_INSPECT
if "!CHOICE!"=="38" goto :F_SSO
if "!CHOICE!"=="39" goto :F_DOMAINS
if "!CHOICE!"=="40" goto :F_HELP
if "!CHOICE!"=="41" goto :F_CUSTOM

echo.
echo   [ERROR] Invalid choice. Please pick 0-41.
pause
goto :MAIN_MENU

REM ============================================
REM   ACCOUNT
REM ============================================

:F_LOGIN
cls
echo.
echo ============================================
echo   Login to Supabase
echo ============================================
echo.
echo   This will open your browser to get a token.
echo   Or paste a token from:
echo   https://supabase.com/dashboard/account/tokens
echo.
call supabase login
echo.
pause
goto :MAIN_MENU

:F_LOGOUT
cls
echo.
echo ============================================
echo   Logout from Supabase
echo ============================================
echo.
set "CONFIRM="
set /p CONFIRM=Are you sure you want to logout? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
set "TOKEN_FILE=%USERPROFILE%\.supabase\access-token"
if not exist "!TOKEN_FILE!" goto :LOGOUT_NO_TOKEN
del "!TOKEN_FILE!"
echo   Access token removed. [OK]
goto :LOGOUT_DONE

:LOGOUT_NO_TOKEN
echo   No stored token found. Already logged out.

:LOGOUT_DONE
echo.
echo   You are now logged out.
echo   Pick 'Login' to sign back in.
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   VERSION
REM ============================================

:F_VERSION
cls
echo.
echo ============================================
echo   Supabase CLI Version
echo ============================================
echo.
call supabase --version
echo.
pause
goto :MAIN_MENU

:F_UPDATE
cls
echo.
echo ============================================
echo   Update Supabase CLI
echo ============================================
echo.
echo   Current version:
call supabase --version
echo.
echo   Updating via Scoop...
call scoop update supabase
echo.
echo   New version:
call supabase --version
echo.
REM === Refresh cached version ===
for /f "tokens=*" %%v in ('supabase --version 2^>nul') do set "SUPA_VER=%%v"
echo   Update done! [OK]
echo.
pause
goto :MAIN_MENU

:F_SERVICES
cls
echo.
echo ============================================
echo   All Supabase Service Versions
echo ============================================
echo.
call supabase services
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   PROJECT SETUP
REM ============================================

:F_INIT
cls
echo.
echo ============================================
echo   Init New Supabase Project
echo ============================================
echo.
echo   Creates a 'supabase' folder here with config files.
echo   Current folder: %SCRIPT_DIR%
echo.
set "CONFIRM="
set /p CONFIRM=Continue? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase init
echo.
pause
goto :MAIN_MENU

:F_LINK
cls
echo.
echo ============================================
echo   Link to Remote Project
echo ============================================
echo.
echo   You need your Project ID (Reference ID).
echo   Find it: Dashboard > Settings > General
echo.
set "PROJECT_ID="
set /p PROJECT_ID=Enter Project ID: 
if "!PROJECT_ID!"=="" (
    echo   [ERROR] Project ID cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase link --project-ref !PROJECT_ID!
echo.
pause
goto :MAIN_MENU

:F_BOOTSTRAP
cls
echo.
echo ============================================
echo   Bootstrap from Template
echo ============================================
echo.
echo   Creates a new project from a starter template.
echo.
call supabase bootstrap
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   LOCAL DEVELOPMENT
REM ============================================

:F_START
cls
echo.
echo ============================================
echo   Start Local Supabase (Docker)
echo ============================================
echo.
echo   Docker Desktop must be running!
echo   Download: https://docker.com/products/docker-desktop/
echo.
echo   First run takes a few minutes (downloading images).
echo.
call supabase start
echo.
pause
goto :MAIN_MENU

:F_STOP
cls
echo.
echo ============================================
echo   Stop Local Supabase
echo ============================================
echo.
echo   1. Stop and keep data
echo   2. Stop and delete all data (clean reset)
echo   0. Go back
echo.
set "STOPCHOICE="
set /p STOPCHOICE=Pick (0-2): 
if "!STOPCHOICE!"=="0" goto :MAIN_MENU
if "!STOPCHOICE!"=="2" goto :F_STOP_CLEAN
call supabase stop
goto :F_STOP_DONE

:F_STOP_CLEAN
echo.
echo   WARNING: This deletes ALL local database data!
set "CONFIRM="
set /p CONFIRM=Are you sure? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase stop --no-backup

:F_STOP_DONE
echo.
pause
goto :MAIN_MENU

:F_STATUS
cls
echo.
echo ============================================
echo   Local Supabase Status
echo ============================================
echo.
call supabase status
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   DATABASE
REM ============================================

:F_DB_PULL
cls
echo.
echo ============================================
echo   DB Pull (Remote to Local)
echo ============================================
echo.
echo   Downloads schema changes from remote database
echo   and saves them as a new migration file.
echo.
call supabase db pull
echo.
pause
goto :MAIN_MENU

:F_DB_PUSH
cls
echo.
echo ============================================
echo   DB Push (Local to Remote)
echo ============================================
echo.
echo   Applies local migration files to remote database.
echo.
set "CONFIRM="
set /p CONFIRM=Continue? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase db push
echo.
pause
goto :MAIN_MENU

:F_DB_RESET
cls
echo.
echo ============================================
echo   DB Reset (Reset Local Database)
echo ============================================
echo.
echo   WARNING: Resets your LOCAL database!
echo   All local data will be lost.
echo   Remote database is NOT touched.
echo.
set "CONFIRM="
set /p CONFIRM=Are you sure? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase db reset
echo.
pause
goto :MAIN_MENU

:F_DB_DIFF
cls
echo.
echo ============================================
echo   DB Diff (Show Changes)
echo ============================================
echo.
echo   Shows what changed in local database.
echo   Enter a name to save as migration file.
echo.
set "DIFFNAME="
set /p DIFFNAME=Migration name (or Enter to just view): 
if "!DIFFNAME!"=="" goto :F_DB_DIFF_VIEW
call supabase db diff -f !DIFFNAME!
goto :F_DB_DIFF_DONE

:F_DB_DIFF_VIEW
call supabase db diff

:F_DB_DIFF_DONE
echo.
pause
goto :MAIN_MENU

:F_DB_DUMP
cls
echo.
echo ============================================
echo   DB Dump (Export Remote Schema)
echo ============================================
echo.
echo   1. Schema only (default)
echo   2. Data only
echo   0. Go back
echo.
set "DUMPCHOICE="
set /p DUMPCHOICE=Pick (0-2): 
if "!DUMPCHOICE!"=="0" goto :MAIN_MENU
if "!DUMPCHOICE!"=="2" goto :F_DB_DUMP_DATA
call supabase db dump
goto :F_DB_DUMP_DONE

:F_DB_DUMP_DATA
call supabase db dump --data-only

:F_DB_DUMP_DONE
echo.
pause
goto :MAIN_MENU

:F_DB_LINT
cls
echo.
echo ============================================
echo   DB Lint (Check for Issues)
echo ============================================
echo.
call supabase db lint
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   MIGRATIONS
REM ============================================

:F_MIG_NEW
cls
echo.
echo ============================================
echo   Create New Migration
echo ============================================
echo.
set "MIGNAME="
set /p MIGNAME=Enter migration name (e.g. add_users_table): 
if "!MIGNAME!"=="" (
    echo   [ERROR] Name cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase migration new !MIGNAME!
echo.
pause
goto :MAIN_MENU

:F_MIG_LIST
cls
echo.
echo ============================================
echo   List All Migrations
echo ============================================
echo.
call supabase migration list
echo.
pause
goto :MAIN_MENU

:F_MIG_UP
cls
echo.
echo ============================================
echo   Apply Pending Migrations
echo ============================================
echo.
call supabase migration up
echo.
pause
goto :MAIN_MENU

:F_MIG_SQUASH
cls
echo.
echo ============================================
echo   Squash Migrations
echo ============================================
echo.
echo   Combines multiple migration files into one.
echo.
call supabase migration squash
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   EDGE FUNCTIONS
REM ============================================

:F_FUNC_NEW
cls
echo.
echo ============================================
echo   Create New Edge Function
echo ============================================
echo.
set "FUNCNAME="
set /p FUNCNAME=Enter function name: 
if "!FUNCNAME!"=="" (
    echo   [ERROR] Name cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase functions new !FUNCNAME!
echo.
pause
goto :MAIN_MENU

:F_FUNC_SERVE
cls
echo.
echo ============================================
echo   Serve Functions Locally
echo ============================================
echo.
echo   Starts a local server for edge functions.
echo   Press Ctrl+C to stop.
echo.
call supabase functions serve
echo.
pause
goto :MAIN_MENU

:F_FUNC_DEPLOY
cls
echo.
echo ============================================
echo   Deploy Edge Function
echo ============================================
echo.
echo   1. Deploy ALL functions
echo   2. Deploy ONE function
echo   0. Go back
echo.
set "DEPCHOICE="
set /p DEPCHOICE=Pick (0-2): 
if "!DEPCHOICE!"=="0" goto :MAIN_MENU
if "!DEPCHOICE!"=="2" goto :F_FUNC_DEPLOY_ONE
call supabase functions deploy
goto :F_FUNC_DEPLOY_DONE

:F_FUNC_DEPLOY_ONE
set "DEPNAME="
set /p DEPNAME=Enter function name: 
if "!DEPNAME!"=="" (
    echo   [ERROR] Name cannot be empty.
    pause
    goto :MAIN_MENU
)
call supabase functions deploy !DEPNAME!

:F_FUNC_DEPLOY_DONE
echo.
pause
goto :MAIN_MENU

:F_FUNC_LIST
cls
echo.
echo ============================================
echo   List All Edge Functions
echo ============================================
echo.
call supabase functions list
echo.
pause
goto :MAIN_MENU

:F_FUNC_DELETE
cls
echo.
echo ============================================
echo   Delete Edge Function
echo ============================================
echo.
set "DELFUNC="
set /p DELFUNC=Enter function name to delete: 
if "!DELFUNC!"=="" (
    echo   [ERROR] Name cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
echo   WARNING: This deletes the function from remote!
set "CONFIRM="
set /p CONFIRM=Are you sure? (Y/N): 
if /i "!CONFIRM!" NEQ "Y" goto :MAIN_MENU
echo.
call supabase functions delete !DELFUNC!
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   PROJECTS AND ORGS
REM ============================================

:F_PROJ_LIST
cls
echo.
echo ============================================
echo   List All Projects
echo ============================================
echo.
call supabase projects list
echo.
pause
goto :MAIN_MENU

:F_ORG_LIST
cls
echo.
echo ============================================
echo   List All Organizations
echo ============================================
echo.
call supabase orgs list
echo.
pause
goto :MAIN_MENU

:F_PROJ_KEYS
cls
echo.
echo ============================================
echo   Show Project API Keys
echo ============================================
echo.
set "PROJID="
set /p PROJID=Enter Project ID: 
if "!PROJID!"=="" (
    echo   [ERROR] Project ID cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase projects api-keys --project-ref !PROJID!
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   SECRETS
REM ============================================

:F_SEC_LIST
cls
echo.
echo ============================================
echo   List All Secrets
echo ============================================
echo.
call supabase secrets list
echo.
pause
goto :MAIN_MENU

:F_SEC_SET
cls
echo.
echo ============================================
echo   Set a Secret
echo ============================================
echo.
echo   Format: SECRET_NAME=secret_value
echo.
set "SECPAIR="
set /p SECPAIR=Enter NAME=VALUE: 
if "!SECPAIR!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase secrets set !SECPAIR!
echo.
pause
goto :MAIN_MENU

:F_SEC_UNSET
cls
echo.
echo ============================================
echo   Remove a Secret
echo ============================================
echo.
set "SECNAME="
set /p SECNAME=Enter secret name to remove: 
if "!SECNAME!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase secrets unset !SECNAME!
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   CODE GENERATION
REM ============================================

:F_GEN_TYPES
cls
echo.
echo ============================================
echo   Generate TypeScript Types
echo ============================================
echo.
echo   1. From local database
echo   2. From remote database (needs Project ID)
echo   0. Go back
echo.
set "GENCHOICE="
set /p GENCHOICE=Pick (0-2): 
if "!GENCHOICE!"=="0" goto :MAIN_MENU
if "!GENCHOICE!"=="2" goto :F_GEN_TYPES_REMOTE
call supabase gen types typescript --local
goto :F_GEN_TYPES_DONE

:F_GEN_TYPES_REMOTE
set "GENID="
set /p GENID=Enter Project ID: 
if "!GENID!"=="" (
    echo   [ERROR] Project ID cannot be empty.
    pause
    goto :MAIN_MENU
)
call supabase gen types typescript --project-id !GENID!

:F_GEN_TYPES_DONE
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   STORAGE
REM ============================================

:F_STORAGE_LS
cls
echo.
echo ============================================
echo   List Storage Objects
echo ============================================
echo.
echo   Format: ss:///bucket-name/path
echo.
set "LSPATH="
set /p LSPATH=Enter path (e.g. ss:///my-bucket): 
if "!LSPATH!"=="" (
    echo   [ERROR] Path cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase storage ls !LSPATH!
echo.
pause
goto :MAIN_MENU

:F_STORAGE_UP
cls
echo.
echo ============================================
echo   Upload to Storage
echo ============================================
echo.
set "SRCFILE="
set /p SRCFILE=Enter local file path: 
if "!SRCFILE!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
set "DESTPATH="
set /p DESTPATH=Enter storage path (e.g. ss:///bucket/file.txt): 
if "!DESTPATH!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase storage cp "!SRCFILE!" "!DESTPATH!"
echo.
pause
goto :MAIN_MENU

:F_STORAGE_DOWN
cls
echo.
echo ============================================
echo   Download from Storage
echo ============================================
echo.
set "REMOTEFILE="
set /p REMOTEFILE=Enter storage path (e.g. ss:///bucket/file.txt): 
if "!REMOTEFILE!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
set "LOCALFILE="
set /p LOCALFILE=Enter local save path: 
if "!LOCALFILE!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase storage cp "!REMOTEFILE!" "!LOCALFILE!"
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   INSPECT
REM ============================================

:F_INSPECT
cls
echo.
echo ============================================
echo   Inspect DB Statistics Report
echo ============================================
echo.
echo   Generates a report of all database statistics.
echo   Includes: cache hit rate, index usage, table sizes,
echo   bloat, vacuum stats, and more.
echo.
call supabase inspect db report
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   SSO / DOMAINS
REM ============================================

:F_SSO
cls
echo.
echo ============================================
echo   Manage SSO Providers
echo ============================================
echo.
echo   1. List SSO providers
echo   2. Show SSO info for project
echo   0. Go back
echo.
set "SSOCHOICE="
set /p SSOCHOICE=Pick (0-2): 
if "!SSOCHOICE!"=="0" goto :MAIN_MENU
if "!SSOCHOICE!"=="2" goto :F_SSO_INFO
call supabase sso list
goto :F_SSO_DONE

:F_SSO_INFO
call supabase sso info

:F_SSO_DONE
echo.
pause
goto :MAIN_MENU

:F_DOMAINS
cls
echo.
echo ============================================
echo   Manage Custom Domains
echo ============================================
echo.
echo   1. Get current custom domain config
echo   2. Create custom domain
echo   3. Activate custom domain
echo   0. Go back
echo.
set "DOMCHOICE="
set /p DOMCHOICE=Pick (0-3): 
if "!DOMCHOICE!"=="0" goto :MAIN_MENU
if "!DOMCHOICE!"=="2" goto :F_DOM_CREATE
if "!DOMCHOICE!"=="3" goto :F_DOM_ACTIVATE
call supabase domains get
goto :F_DOM_DONE

:F_DOM_CREATE
set "DOMNAME="
set /p DOMNAME=Enter custom domain: 
if "!DOMNAME!"=="" (
    echo   [ERROR] Cannot be empty.
    pause
    goto :MAIN_MENU
)
call supabase domains create --custom-hostname !DOMNAME!
goto :F_DOM_DONE

:F_DOM_ACTIVATE
call supabase domains activate

:F_DOM_DONE
echo.
pause
goto :MAIN_MENU

REM ============================================
REM   OTHER
REM ============================================

:F_HELP
cls
echo.
echo ============================================
echo   Supabase CLI - Full Help
echo ============================================
echo.
call supabase --help
echo.
pause
goto :MAIN_MENU

:F_CUSTOM
cls
echo.
echo ============================================
echo   Run Custom Supabase Command
echo ============================================
echo.
echo   Type any supabase command arguments.
echo   Example: db diff -f my_change
echo   Example: functions serve --no-verify-jwt
echo   Example: inspect db bloat
echo.
set "CUSTOMCMD="
set /p CUSTOMCMD=supabase 
if "!CUSTOMCMD!"=="" (
    echo   [ERROR] Command cannot be empty.
    pause
    goto :MAIN_MENU
)
echo.
call supabase !CUSTOMCMD!
echo.
pause
goto :MAIN_MENU

:EXIT_APP
echo.
echo   Goodbye! Happy coding with Supabase!
echo.
pause
exit /b 0