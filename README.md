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
| stop | press **Stop** or **Esc** in Claude Code. The mouse stops and the glow goes off |

## Install

You need Windows 10 or 11 and [Claude Code](https://claude.com/claude-code).

Type the commands in a **terminal** (press Start, type `powershell`, press Enter). Any folder is fine, you do not need `cd`. Run them one at a time and wait for each to finish.

**1.** Install PowerShell 7. Skip this if you have it.

```
winget install Microsoft.PowerShell
```

**2.** Add LoomCursor from GitHub.

```
claude plugin marketplace add huunhan2261/loomcursor
```

**3.** Install it.

```
claude plugin install loomcursor@loomcursor
```

**4.** Close Claude Code and open it again.

**5.** Check it. This should list `loomcursor` as enabled.

```
claude plugin list
```

Prefer the Claude Code chat box? Steps 2 and 3 work there too: type `/plugin` instead of `claude plugin`.

## First try

Open an empty Notepad, then type in the Claude Code chat:

> Take the mouse and type hello in Notepad. Do not save.

## Good to know

- Not yet tried on real projects. Work on a copy of your file.
- Screenshots of the main screen go to Anthropic, like your chat. Close private windows. They can be taken without an approval.
- It clicks and types only in the programs named in the dialog. This is a guard, not a lock: keep Claude Code's permission prompts on.
- Claude is told to sync, overwrite, delete or send only if you asked for it.
- It uses the main screen only. The PC must stay unlocked and awake.
- Clicks do nothing? The program may run as administrator. Start it normally.

## What is inside

| Part | What it does |
|---|---|
| **Skill** `take-the-mouse` | The instructions Claude reads: when to use the mouse, how to ask, how to work safely, tips for Revit. Claude loads it when a job needs it, or when you type `/loomcursor:take-the-mouse` |
| **Script** `job.ps1` | Shows the dialog and the green glow, keeps the approval |
| **Script** `hand.ps1` | Takes screenshots, moves the mouse, clicks and types |
| **Hook** `SessionEnd` | Runs by itself when a Claude Code session ends, and removes the approval that session asked for |

What happens, step by step:

```mermaid
flowchart TD
    A["You ask Claude for something"] --> B{"Can an API or a command do it?"}
    B -- yes --> C["Claude does it without the mouse"]
    B -- no --> D["Dialog: may I use the mouse?"]
    D -- "Don't allow" --> E["The mouse is not used"]
    D -- "Allow, or no answer in 5 s" --> F["Green glow on"]
    F --> G["Look at the screen"]
    G --> H["Click or type one small step"]
    H -- "not finished" --> G
    H -- finished --> I["Check the result, glow off, PC is yours again"]
```

The approval is a small file, `%LOCALAPPDATA%\loomcursor\grant.json`. Without it, `hand.ps1` does not click or type.

Between jobs nothing runs in the background.

```
loomcursor/
  .claude-plugin/          name, version, description
  hooks/hooks.json         the hook
  skills/take-the-mouse/   SKILL.md, job.ps1, hand.ps1
  tests/                   checks for developers
  docs/                    the picture above
```
