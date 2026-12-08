---
name: csv-to-json
description: Convert a CSV file into a JSON array of objects, using the header row as keys. Use when the user wants to turn CSV data into JSON.
metadata:
  version: "0.1.0"
---

# CSV to JSON

1. Read the CSV file the user names.
2. Use the first row as keys and write one object per remaining row to a `.json` file next to the input.
