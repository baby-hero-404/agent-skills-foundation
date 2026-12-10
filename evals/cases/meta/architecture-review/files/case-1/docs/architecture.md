# Architecture

## Layers

- `src/domain/` holds the business rules. It must not import from `src/infra/`.
- `src/infra/` holds storage and network code, and may import from `src/domain/`.
