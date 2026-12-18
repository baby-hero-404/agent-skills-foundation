---
name: change-log
description: Generate a changelog from conventional commits. Use when asked for a changelog.
license: MIT
metadata:
  version: "0.1.0"
---

# Change Log

Read the supplied conventional commits. Group the entries by type unless the user sets `group_by` to `package` in `changelog.toml`. In package mode, use the commit scope as the package heading. Put unscoped entries under `Other`. Return Markdown.
