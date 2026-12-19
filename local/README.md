# Local notes (not upstream)

PickupAll is LoneWolfYamamoto's mod (MIT, https://github.com/LoneWolfYamamoto/PickupAll),
cloned at upstream commit c610063 (1.1.0). Our additions live on the `local`
branch: this folder, and one change to `Plugin.cs` (version 1.1.0-local.1,
2026-12-19, at the user's request): the setting `PickAfterQuestComplete` (on by
default) keeps picking up after the quest objective is done, where upstream
stops at completion. A failed, abandoned or left quest still stops it.

- Build and stage for ModProfiles: `powershell -ExecutionPolicy Bypass -File local\Build.ps1`.
  It uses HunterTools' local .NET 8 SDK and `ref\SharpPluginLoader.Core.dll`
  (SPL 2.0.0 Core, hash checked), and writes `artifacts\package\` plus
  `artifacts\package.json`, the pointer `ModProfiles\registry.json` uses.
- Registered in ModProfiles as package `PickupAll` (2026-12-05); tick it in a
  profile to install it. Its config, `PickupAll.json`, is created by the mod
  in its plugin folder on the first start (see the upstream README).
- Upstream targets game build 421810 with SharpPluginLoader 2.0.0.
- To update: `git fetch origin`, merge or rebase `local` on the new tag, rebuild.
