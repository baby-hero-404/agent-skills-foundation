# recipe-box

A small Python web app where one family keeps its recipes.

- One process, a handful of users who all know each other, one small server.
- Data lives in a local SQLite file, `recipes.db`, table `recipes(id, title, ingredients, steps, created_by)`.
- `title` is not unique today: two people can save a recipe with the same title.
- Recipes are created one at a time through a web form in `forms.py`.
- A nightly job copies `recipes.db` to a backup folder.
