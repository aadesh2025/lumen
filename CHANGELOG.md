# Changes

## Unreleased

### Fixed

- On a fresh SDDM with no remembered user, the login screen used the name `user` instead of the real account.
- The session name was blank until clicked.
- `lumen --help` works, and `lumen get`, `set` and `test` explain what is wrong.

### Added

- Command-line, login and design tests (`./tests/run.sh`).

## 0.1.0 (early release)

- 39 animated login designs for SDDM (Qt 6), with a picker app and the `lumen` command.
- One-command install, update and uninstall.
- Effects are drawn at about 720p for smoother animation.
- Known limit: nobody has yet logged in through the Lumen screen on a real computer.
