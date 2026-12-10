from fastapi import FastAPI

from shop.cart import cart_total

app = FastAPI()


@app.get("/total")
def total(items: str, rate: int = 0) -> dict:
    return {"cents": cart_total([int(x) for x in items.split(",")], rate)}


def run() -> None:
    import uvicorn

    uvicorn.run(app)
