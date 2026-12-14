# Vision

## Problem

Family recipes are spread across paper cards and chat messages, so nobody finds one quickly.

## Users

- The four members of one family, on one shared computer.

## Goals

- Keep every family recipe title in one file and find it from the terminal.

## Non-goals

- No web server, no accounts, no sharing outside the family.

## Scopes

1. Add and list recipes (done).
2. Next: find recipes by a word in the title.

## Acceptance criteria for scope 2

- `find <word>` prints every title that contains the word, ignoring case, in the order the recipes were added.
- `find` with a word no title contains prints nothing and exits with code 0.

## Success criteria

- A family member finds a recipe in under ten seconds.
