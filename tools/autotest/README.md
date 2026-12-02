# In-game test (Windows with Arma 3 only)

`run.ps1 [-Build]` starts Arma with CBA, ACE, ACM Extended (Workshop folders in `C:\SteamLibrary`),
the EFAK build (`.hemttout\build`) and a throwaway `@efak_autotest` mod built by `make_autotest.py`.
That mod starts a VR mission from the main menu which runs `test_acme.sqf` and logs every check as
`EFAK-TEST` to the RPT. The run ends at the summary line (`EFAK-TEST <n> ok, <m> FAIL`), copies the RPT
to `last.rpt` and stops only the Arma it started.

Arma is kept as a small always-on-top window in the bottom right corner (a minimized or covered Arma
stops simulating); do not close it, the run ends it. Own profile `EFAK_autotest`.

Options: `-Efak <folder>` another EFAK build (e.g. an older version as a control), `-NoAcme`,
`-Profile <name>`, `-Secs <n>` upper limit.

`test_acme.sqf` also works pasted into the debug console (Local Exec).

The mission.sqm must be in the editor's own format (EditorData, AddonsMetaData, ScenarioData): a
hand-written minimal one leaves `playMission` silently in the main menu.
