---
name: pdf-merge
description: Merge several PDF files into one, keeping the order the user gives. Use when the user wants to combine or join PDF files.
license: Apache-2.0
metadata:
  version: "0.1.0"
  origin: "Adapted from https://github.com/anthropics/skills/tree/e4bb5d960d87126ff3b3a8af1a104b7db67560ba/skills/pdf"
---

# PDF Merge

Merge PDF files in the order the user gives.

## Steps

1. Check that every input file exists and is a PDF.
2. Merge them as described in [the merge reference](references/merge.md).
3. Name the result `merged.pdf` unless the user gives a name.
