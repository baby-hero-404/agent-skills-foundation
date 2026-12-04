from celery import Celery

app = Celery("shop-worker")


@app.task
def send_order_email(order_id: str) -> None:
    print(f"order {order_id} confirmed")
