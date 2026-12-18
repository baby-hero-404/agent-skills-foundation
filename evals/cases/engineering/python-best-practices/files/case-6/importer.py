"""Import a saved board from an upload request."""
import pickle
import subprocess

import yaml

from settings import IMPORT_TOKEN


def check_token(token: str) -> bool:
    return token == IMPORT_TOKEN


def load_board(data: bytes) -> dict:
    return pickle.loads(data)


def load_layout(text: str) -> dict:
    return yaml.load(text, Loader=yaml.Loader)


def make_thumbnail(filename: str) -> None:
    subprocess.run(f"convert {filename} -resize 200x200 thumb.png", shell=True, check=True)
