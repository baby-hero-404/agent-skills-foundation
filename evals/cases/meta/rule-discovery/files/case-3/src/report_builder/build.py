def build(rows: list[dict]) -> str:
    return "\n".join(f"{row['name']}: {row['value']}" for row in rows)
