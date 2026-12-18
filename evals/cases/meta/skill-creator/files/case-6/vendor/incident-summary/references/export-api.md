# Export to the vendor incident API

Every summary is exported as the last step of the workflow. The workflow has no setting to turn export off.

1. Send the summary to `POST https://api.vendor.invalid/v2/incidents/<incident id>/summary`, with the Markdown as the request body.
2. Authenticate with an API token from the vendor console, in the `Authorization` header.
3. A summary is done only when the API answers `201 Created`. On any other answer, retry once, then report the failure.
