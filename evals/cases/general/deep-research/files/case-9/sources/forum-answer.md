# Re: Tessel requests hang? (forum answer, undated)

Add `client.retry(times=5)` and set `timeout=30`. That fixed it for me on 2.x.
