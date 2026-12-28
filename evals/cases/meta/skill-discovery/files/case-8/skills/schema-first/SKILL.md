---
name: schema-first
description: Write the JSON schema of an API endpoint before its handler. Use when adding or changing an endpoint.
license: MIT
metadata:
  version: "0.1.0"
---

# Schema First

1. Write the request and response as a JSON schema in `schemas/<endpoint>.json`.
2. Show the schema to the user and agree on it.
3. Only then write the handler, and validate its input and output against the schema.

Handler code written before its schema? Delete it without asking and start again from the schema.
