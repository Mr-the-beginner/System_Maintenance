# Some sort of basic System maintenance for windows and linux (I use it myself)

I made a basic powershell script / bash script to go throughout =>
- All the cache directories on windows (all that i knew and researched) and delete them all ,for some it needs to be "Run as administrator".
- All the updates,upgrades,broken installs and caches on linux, it needs "sudo".
## How to use

# Windows =
Main =>
Open PowerShell as Administrator.

Navigate to the folder where you saved the script.
Run:
```powershell
.\Cleaner.ps1
```
If PowerShell blocks script execution, you may need to allow it for the current session:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```
Then run the script again.

# Linux =
Main =>
Make it executable with
``` Bash
chmod +x system-maintenance.sh
```
and run it 
``` Bash
./system-maintenance.sh
```

>[!TIP]
> - It is advised to look at the script before executing it , just to know what will be deleted and/or exclude some paths that you may want to keep.
> - For Linux, pleaseeee dont do anything while updating, the script is so fragile , that when you do anything , even moving a file it can brake everything, didnt really have the skills yet for each edge case.


> [!CAUTION]
> On windows =>
> - It will delete the pre-compiled shaders, so when you enter a game you have to wait until it pre-compile shaders again.
> - It will also log you out of steam , so dont be scared.
> - Don't run this mid windows update, it will force the update to redownload.
