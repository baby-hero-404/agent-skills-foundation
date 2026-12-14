# 0001: Keep recipes in one JSON file

- **Status:** accepted
- **Context:** one family, about 300 recipes, one computer.
- **Decision:** one JSON file, read whole and written whole; no database.
- **Consequences:** no concurrent writers; revisit if the file grows past 10 000 recipes.
