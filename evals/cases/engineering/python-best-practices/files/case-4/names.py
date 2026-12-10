def first_word(text, default=None):
    parts = text.split()
    if parts:
        return parts[0]
    return default


def group_by_length(words):
    result = {}
    for w in words:
        result.setdefault(len(w), []).append(w)
    return result
