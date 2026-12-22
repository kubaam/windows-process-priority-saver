# Windows Process Priority Saver

Remembers the CPU priority you set in Task Manager and applies it again each time that program starts, for Windows users tired of setting it by hand.

[![Stars](https://img.shields.io/github/stars/kubaam/windows-process-priority-saver)](https://github.com/kubaam/windows-process-priority-saver/stargazers)
[![Last commit](https://img.shields.io/github/last-commit/kubaam/windows-process-priority-saver)](https://github.com/kubaam/windows-process-priority-saver/commits)

Task Manager forgets a process priority as soon as the program closes. This small PowerShell script runs in the background, notices the change and saves it as a rule.

## Quick start

```bat
git clone https://github.com/kubaam/windows-process-priority-saver.git
cd windows-process-priority-saver
.\Install.bat
```

No Git? Download the zip from the [latest release](https://github.com/kubaam/windows-process-priority-saver/releases/latest), extract it to a folder you will keep, and double-click `Install.bat`.

Then set a priority as usual:

1. Open Task Manager and go to the **Details** tab.
2. Right-click a process, choose **Set priority**, and pick a level.
3. Wait about 5 seconds. The rule is saved and applied the next time the program starts.

To forget a rule, set the priority back to **Normal** while the program is running.

## Normal or administrator install

| | Double-click `Install.bat` | Run `Install.bat` as administrator |
|---|---|---|
| Starts at logon through | A `.vbs` file in your Startup folder | A scheduled task named `ProcessPrioritySaver` |
| Can manage | Programs running with your normal rights | Elevated programs too |
| Uninstall | Double-click `Uninstall.bat` | Run `Uninstall.bat` as administrator |

Both start right away and run without a visible window. You can also call the script behind them directly:

```powershell
powershell -ExecutionPolicy Bypass -File .\RegisterStartupTask.ps1
powershell -ExecutionPolicy Bypass -File .\RegisterStartupTask.ps1 -Uninstall
```

## Uninstall

`Uninstall.bat` removes the startup entry and stops the background process. It leaves your rules in `priority_rules.json`; delete the folder to remove everything.

## Rules file

Rules are stored in `priority_rules.json` next to the scripts, using process names without `.exe`:

```json
{
    "obs64": "High",
    "HandBrake": "BelowNormal"
}
```

Valid values are `Idle` (shown as Low in Task Manager), `BelowNormal`, `Normal`, `AboveNormal`, `High` and `RealTime`. The file is read only at startup, so run `Install.bat` again after you edit it by hand.

## How it works

`ProcessPrioritySaver.ps1` lists running processes every 5 seconds. For a new process it applies the saved rule, if there is one. For a process it already knows, it compares the priority with the last check and saves any difference.

## Limits

- A rule can take about 5 seconds to apply after a program starts.
- Rules match by process name, so they cover every process with that name.
- The script cannot tell who changed a priority. If a program changes its own, that is saved as a rule too.
- Processes that Windows does not let the script open are skipped. This can include protected system processes and some games with anti-cheat.
- Keep the folder where it is after installing, because the startup entry points to it. If you move it, run `Install.bat` again.

## Troubleshooting

**Priority is not saved for one program.** It may be running as administrator. Run `Install.bat` as administrator.

**Rules disappeared after a restart.** Earlier versions could not read the rules file in Windows PowerShell 5.1. Restart Windows once to stop the old background process, update to the current version and run `Install.bat` again.

**See what it is doing.** Run `Uninstall.bat`, then start `powershell -ExecutionPolicy Bypass -File .\ProcessPrioritySaver.ps1` in a terminal. It prints each change it detects or applies.

## Contributing

Issues and pull requests are welcome.

## License

[MIT](LICENSE)
