# Spec: product search, first version

Status: approved (2026-09-02)

## Goal
Let staff find a product by name in the admin area.

## Decisions
- D1: Use `ILIKE '%term%'` on `name`; good enough for a first version.
- D2: Search product names only, not descriptions.
- D3: Show the first 50 matches, no pagination.
- D4: Admin area only.

## Verify
- Search "lamp", expect products whose name contains "lamp".
- Search a word no product has, expect "No products found".
