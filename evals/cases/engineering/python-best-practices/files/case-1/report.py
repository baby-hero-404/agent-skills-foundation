import json


def load_rows(path, rows=[]):
    try:
        with open(path) as f:
            for line in f:
                rows.append(json.loads(line))
    except:
        pass
    return rows


def total(rows, key):
    t = 0
    for r in rows:
        t += r[key]
    return t
