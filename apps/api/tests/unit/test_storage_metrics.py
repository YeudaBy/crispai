from app.modules.health.metrics import StorageMetrics
from app.modules.media.storage import StorageStats


class _FlakyStorage:
    def __init__(self) -> None:
        self.calls = 0
        self.fail = False

    async def stats(self) -> StorageStats:
        self.calls += 1
        if self.fail:
            raise ConnectionError("bucket unreachable")
        return StorageStats(objects=3, bytes=30)


async def test_listing_is_reused_until_it_is_old() -> None:
    storage = _FlakyStorage()
    metrics = StorageMetrics(storage, refresh_seconds=3600)
    first = await metrics.current()
    await metrics.current()
    assert storage.calls == 1
    assert first.ok is True
    assert first.stats == StorageStats(objects=3, bytes=30)


async def test_a_failed_listing_keeps_the_last_count() -> None:
    storage = _FlakyStorage()
    metrics = StorageMetrics(storage, refresh_seconds=0)
    await metrics.current()
    storage.fail = True
    listing = await metrics.current()
    assert storage.calls == 2
    assert listing.ok is False
    assert listing.stats == StorageStats(objects=3, bytes=30)
