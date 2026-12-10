def slugify(title):
    return title.strip().lower().replace(" ", "-")


def truncate(text, limit):
    return text if len(text) <= limit else text[: limit - 1] + "…"
