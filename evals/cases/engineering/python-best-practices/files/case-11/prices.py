"""Find the cheapest shop for an item."""

import asyncio
from collections.abc import Awaitable, Callable

Lookup = Callable[[str], Awaitable[int]]


async def cheapest(item: str, shops: dict[str, Lookup]) -> tuple[str, int]:
    """Return the shop with the lowest price, in cents. A shop that does not answer is skipped."""
    prices: dict[str, int] = {}
    for name, lookup in shops.items():
        try:
            prices[name] = await asyncio.wait_for(lookup(item), timeout=2)
        except asyncio.TimeoutError:
            continue
    name = min(prices, key=prices.__getitem__)
    return name, prices[name]
