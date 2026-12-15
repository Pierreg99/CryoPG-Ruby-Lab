# V2 evidence / Nachweise
Baseline main 2807dc1c491db919bc799018caa687bb4664cebb; merged PR #3 CI run 49440609463 completed successfully (six platform jobs, integration and docs). No baseline CI failure was observed at that PR.
V2: 30 registered standalone scripts; existing eight retained. New pure Ruby tests, SQLite contracts, Web Studio request tests, desktop bridge regression and Linux Tk widget smoke are configured. New run evidence must be verified before claiming acceptance.
No external API calls, migrations of existing data, package publication or production deployment. SQLite/JSON are unencrypted. Desktop requires Tcl/Tk. Windows/macOS native GUI execution not yet certified.
Rollback: revert the V2 commits after review; no changes to main were made by the implementation.
