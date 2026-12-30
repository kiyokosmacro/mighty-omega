# Releasing

This page is for maintainers. If you're contributing, you don't need any of this.

Pushing never reaches users. They only get an update when you publish a release on GitHub.

## Making a new version

1. Raise the number in `VERSION.json`. This is the only place for versions:

   ```json
   {
     "macro": "5.0.1",
     "pvp": "1.0.0",
     "cook": "1.0.0"
   }
   ```

   There is one setup for all apps and it is named after `macro`, so raise `macro` too when only PvP or AutoCook changed.

2. Commit it as `chore: release 5.0.1` and push it to `main`.
3. GitHub builds the setup and makes a **draft** release with notes from the commits. You can watch it under **Actions**.
4. Open the draft under **Releases**, read the notes, install the setup on your own PC and try it.
5. Click **Publish release**. From then on everyone gets the update.

Found a bug before publishing? Fix it, push it, then click **Actions → Release → Run workflow**. It builds the setup into the same draft again. The notes stay as they are.

The three files in the release (the setup, the `.sig` and `VERSION.json`) all have to stay there, the apps need them to update.

## Making a setup on your own PC

```sh
powershell -ExecutionPolicy Bypass -File installer/build.ps1
```

It needs AutoHotkey v1.1 with its compiler, NSIS and the update key. The setup and its `.sig` file end up in `dist`.
