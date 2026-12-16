import os

API_TOKEN = os.environ["API_TOKEN"]
DB_URL = os.environ["DB_URL"]
TIMEOUT = int(os.environ.get("TIMEOUT", "30"))
