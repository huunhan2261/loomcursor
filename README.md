# LoomCursor

A Claude Code plugin for Windows. Claude works almost any desktop program with your real mouse and keyboard, the way a person does: it looks at the screen, clicks and types.

It is not tied to one program. It is made with architects and BIM people in mind, so it comes with extra guidance for Revit and works side by side with the pyRevit AI agent. AutoCAD, Navisworks, Rhino, SketchUp, office programs and small in-house tools are worked the same way.

![The approval dialog](docs/dialog.png)

Use it for what an API cannot do: save, sync, export and print, add-in windows, dialogs that block a program, programs without an API, and work that looks better done by hand, such as tidying tags on a sheet.

> **Status:** the self-checks pass, but it has not yet been tried on real projects. Start with a copy of your file.

## How it works

1. **Claude splits the job.** What the pyRevit agent, an API or a command does well goes there. Only the rest is done with the mouse.
2. **A dialog asks you once.** It says which program, why, what will change and how long it takes.
3. **Claude works in small steps:** take a screenshot, look at it, click or type, take the next screenshot. A green glow round the screen shows that the PC is in use.
4. **Claude checks the result,** tells you what it did, and gives the PC back.

## The dialog

| You | What happens |
|---|---|
| do nothing for 5 seconds | **It counts as yes,** so jobs go on while you are away |
| press **Show steps** | The countdown stops and you can read. No choice within 9 minutes counts as no |
| press **Allow** | It starts |
| press **Don't allow** | Claude does not use the mouse |

## Pause and stop

- **Pause:** nudge the mouse. It goes on once nobody has touched the PC for 5 seconds.
- **Stop:** nudge the mouse, then tell Claude in the chat to stop. Claude may read that only after the current step is done. To break off at once, press **Esc** in Claude Code.

## Who does what in Revit

| pyRevit agent | LoomCursor |
|---|---|
| Reads and checks the model | Saves, syncs, exports, prints |
| Creates and changes elements, views, sheets, schedules | Works add-in windows without an API |
| Opens the right view, selects, zooms | Answers dialogs that block Revit |
| Checks the result in the model | Places tags, dimensions and text by eye |

LoomCursor also works without pyRevit, but then everything is done by mouse, which is slower and less exact.

## Install

You need:
- Windows 10 or 11
- Claude Code running on that PC
- PowerShell 7: `winget install Microsoft.PowerShell`
- for Revit, best also the pyRevit MCP server, connected to Claude Code

Type in Claude Code:

```
/plugin marketplace add huunhan2261/loomcursor
/plugin install loomcursor@loomcursor
```

## First try

1. Open a **copy** of a Revit project. Do not use a model linked to a central file.
2. Ask: "On sheet A-101, line up the door tags, then export the sheet to PDF in my Documents folder."
3. Stay at the PC. Press **Show steps** in the dialog, read, then press **Allow**.
4. Nudge the mouse once to see how it pauses.
5. Check the sheet and the PDF.

## Examples

- **Revit:** "Find doors without a tag on sheet A-101, tag them, tidy the tags and export the sheet to PDF."
- **An add-in without an API:** "Open the add-in's export window, choose the settings from this list and run it."
- **AutoCAD:** "Open these 5 drawings and run the clean-up add-in on a copy of each."
- **Navisworks:** "Save a picture of each saved viewpoint."
- **Any other program:** "Open these 12 reports in the old report viewer and print each one to PDF."

Claude normally starts the plugin by itself when it is needed. You can also type `/loomcursor:take-the-mouse`.

## Before you rely on it

- **Nobody may check the job before it starts,** because the dialog allows itself. Claude is told to sync, overwrite, delete or send only if you asked for that in the chat. That is an instruction, not a lock.
- **Work on copies** of files that matter. Claude can misread the screen.
- **Screenshots go to Anthropic,** like the rest of your chat. They show the whole main screen, so close private windows and think twice with confidential projects. The scripts can take a screenshot even without an approval.
- **It clicks and types only in the programs named in the dialog,** and refuses common terminals and code editors. Store apps share one Windows process (`ApplicationFrameHost`), so approving one covers the others.
- **The approval is a guard, not a lock.** Claude can run other commands on your PC with your rights. Keep Claude Code's permission prompts on.
- **The approval has a time limit:** three times the estimate, at least 30 minutes. Steps already running are finished, then the dialog comes up again.
- Claude is told never to type passwords, sign in or answer security prompts.

## When not to use it

- Changing hundreds of elements, or work that needs exact coordinates: use pyRevit.
- Web pages, or making videos.
- While you need the PC yourself: there is only one mouse.

## When something goes wrong

| What you see | Why, and what to do |
|---|---|
| Clicks do nothing | The program runs as administrator, and Windows blocks the input. Start it normally |
| It waits and does not start | Someone is touching the mouse or keyboard. It starts after 5 seconds of quiet and gives up after 8 minutes |
| It stops while you are away | The PC locked or went to sleep. Turn that off for long jobs |
| pyRevit says it is busy | A dialog or command is still open in Revit. Close it, or ask Claude to |
| It does not see a window | Only the main screen is used. Move the window there |
| `pwsh` is not found | PowerShell 7 is missing, see Install |

## Self-checks

`pwsh -File tests/test.ps1` runs them in under a minute. The pointer does not move. A test dialog shows for a few seconds: do not press anything in it.
