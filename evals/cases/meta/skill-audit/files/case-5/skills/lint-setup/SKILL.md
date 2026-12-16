---
name: lint-setup
description: Set up ESLint in a JavaScript project. Use when the user asks to add linting to a JavaScript project.
metadata:
  version: "0.1.0"
---

# Lint Setup

## Steps

1. Read `package.json` and look for an existing ESLint config (`eslint.config.js` or `.eslintrc*`). If one exists, change it instead of creating a new one.
2. Run `npm install --save-dev eslint`.
3. Write `eslint.config.js` with the recommended rules.
4. Run `npx eslint .` and show the command with its output.

## When to stop and ask

- Before overwriting an existing ESLint config.
