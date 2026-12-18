# Migrating from the built-in parser (Swiftparse documentation)

Swiftparse raises its own `ParseError` instead of the built-in error type, so error handlers must change. It has no streaming parser. Numbers with a decimal point are returned as exact decimals unless you pass `floats=True`.
