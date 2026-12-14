# Recipe box

A command-line tool that keeps family recipe titles in one file. Goals and scope: [docs/vision.md](docs/vision.md).

## Install

Python 3.12, standard library only; nothing to install.

## Use

- `python3 src/app.py <title>` adds a recipe and lists all titles.
- `python3 src/app.py` lists all titles.

## Check

`make check` compiles the sources and runs every test.
