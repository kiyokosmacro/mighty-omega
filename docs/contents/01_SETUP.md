# Setup

Kiyoko's Mighty Omega Macro is made with [AutoHotkey v1.1](https://www.autohotkey.com/download/ahk-install.exe). Version 2 does not work, the language is different.

## Get the code

Fork the repo on GitHub, then:

```sh
git clone https://github.com/YOUR-NAME/mighty-omega.git
cd mighty-omega
git switch -c my-change
```

## Run it

Double click one of the `.ahk` files in the root folder, there is nothing to build. After a change, start it again.

## A new file

Add an `#Include` line for it in the `.ahk` file of the app. Every file starts with a short text that says what it does.

A folder has files or subfolders, not both, and about 5 files at most. If it gets more, group them in subfolders.

For a new PvP macro, make a file in `src/pvp/macros` and add a line to `src/pvp/macros/list.ahk`.

## Your settings

They are in `%LOCALAPPDATA%\KiyokoMacro\settings.ini`, `pvp.ini` for PvP and `cook.ini` for AutoCook. Close the app before you edit them.

## Dev testing

1. Start `Kiyoko's Mighty Omega Macro.ahk` once and close it.
2. Open `%LOCALAPPDATA%\KiyokoMacro\settings.ini` and add this at the end:

   ```ini
   [Additional_Settings]
   DevMode=1
   ```

   If `[Additional_Settings]` is already there, only add `DevMode=1` below it.

3. Start it again. **Settings** now has a **Dev testing** button.

Logs older than 7 days are deleted when the macro starts. Look at the pictures before you send them to someone, the names of other players can be in them.

DevMode only works with the `.ahk`, not with the installed app.

---

#### [02. Committing ➔](/docs/contents/02_COMMITING.md)
