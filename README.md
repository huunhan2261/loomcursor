# LoomCursor

A Claude Code plugin for Windows. Claude uses your real mouse and keyboard to work almost any program.

Made for architects and BIM: it works well with Revit and the pyRevit AI agent, but is not tied to them.

![The approval dialog](docs/dialog.png)

## What it is for

- Save, sync, export and print
- Add-ins and programs without an API
- Dialogs that block a program
- Work that looks better by hand, like tidying tags on a sheet

If an API or a command can do the job, Claude uses that first. It is faster.

## How it works

1. A dialog asks you once per job. **No answer in 5 seconds means yes.**
2. Claude looks at the screen, clicks or types, and looks again. A green glow shows it is working.
3. Claude checks the result and gives the PC back.

| To | Do this |
|---|---|
| read before it starts | press **Show steps**, the countdown stops |
| refuse | press **Don't allow** |
| pause | nudge the mouse |
| stop | tell Claude in the chat, or press **Esc** in Claude Code |

## Install

You need Windows 10 or 11, Claude Code and PowerShell 7 (`winget install Microsoft.PowerShell`). In Claude Code:

```
/plugin marketplace add huunhan2261/loomcursor
/plugin install loomcursor@loomcursor
```

Then just ask, for example: "Tidy the door tags on sheet A-101 and export it to PDF."

## Good to know

- Not yet tried on real projects. Work on a copy of your file.
- Screenshots of the main screen go to Anthropic, like your chat. Close private windows. They can be taken without an approval.
- It clicks and types only in the programs named in the dialog. This is a guard, not a lock: keep Claude Code's permission prompts on.
- Claude is told to sync, overwrite, delete or send only if you asked for it.
- It uses the main screen only. The PC must stay unlocked and awake.
- Clicks do nothing? The program may run as administrator. Start it normally.

Self-checks: `pwsh -File tests/test.ps1`
