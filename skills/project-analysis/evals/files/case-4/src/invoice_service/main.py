from fastapi import FastAPI

app = FastAPI()


def run() -> None:
    import uvicorn

    uvicorn.run(app)
