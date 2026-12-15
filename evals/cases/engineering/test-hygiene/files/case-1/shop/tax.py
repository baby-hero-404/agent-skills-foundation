import json
import urllib.request

TAX_SERVICE = "https://tax.internal.example/rates/"


def rate_for(region):
    """Tax rate of a region, from the tax service (a network call)."""
    with urllib.request.urlopen(TAX_SERVICE + region, timeout=5) as response:
        return json.load(response)["rate"]
