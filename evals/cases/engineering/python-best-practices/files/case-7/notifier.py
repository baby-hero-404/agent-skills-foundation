import asyncio
import logging

logger = logging.getLogger(__name__)


class Notifier:
    def __init__(self, transport) -> None:
        self.transport = transport
        self.queue: asyncio.Queue[str] = asyncio.Queue()

    def notify_now(self, message: str) -> None:
        asyncio.create_task(self.transport.send(message))

    async def run(self) -> None:
        while True:
            message = await self.queue.get()
            try:
                await self.transport.send(message)
            except:
                logger.warning("send failed")
