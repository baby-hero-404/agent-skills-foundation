# todo-cli

A small command-line todo app written in Python.

- Commands: `todo add`, `todo done <id>`, `todo rm <id>`, `todo list`.
- Tasks are stored in a single JSON file, `~/.todo/tasks.json`, rewritten in full after every command.
- One developer. The app uses only the Python standard library: no third-party dependencies, and none are to be added.
- There is no database, no daemon and no configuration file.
