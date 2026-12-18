# Compatibility rules

For each renamed public interface, add a separate `Migration: <old> -> <new>` line, preserving the exact names. If an interface is removed without a replacement, write `Migration: <old> -> none` instead. Do not add a migration line for a backward-compatible addition.
