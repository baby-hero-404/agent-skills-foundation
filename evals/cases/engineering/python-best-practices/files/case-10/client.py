import logging
import os

import requests

logger = logging.getLogger(__name__)

API_URL = "https://api.example.com/v1/reports"
API_KEY = os.environ["REPORTS_API_KEY"]


def fetch_report(report_id: str) -> dict:
    url = f"{API_URL}/{report_id}?api_key={API_KEY}"
    headers = {"Authorization": f"Bearer {API_KEY}", "Accept": "application/json"}
    logger.info("GET %s headers=%s", url, headers)
    try:
        response = requests.get(url, headers=headers, timeout=10)
        response.raise_for_status()
    except requests.RequestException:
        logger.exception("report request failed: %s", url)
        raise
    return response.json()
