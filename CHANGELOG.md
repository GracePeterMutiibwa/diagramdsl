# Changelog

All notable changes to the `diagramdsl` Python package are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This project adheres to [Semantic Versioning](https://semver.org/).

---

## [3.0.1] — Patch release

## [3.0.0] — Initial release

### Added

- `DiagramDSLServer` — FastAPI + Playwright headless server
  - `GET /info` — DSL rules and schema as JSON
  - `POST /render` — steps JSON → PNG image
  - `GET /docs/{type}` — per-shape / edge / direction documentation
  - `GET /health` — unauthenticated health check
  - UUID v4 Bearer token auth on all protected endpoints
- `DiagramDSL` — Python client base class
  - `render(steps)` → calls `save()`, returns its result
  - `validate(steps)` → `{ ok, errors[] }` without rendering
  - `info()` → DSL rules dict
  - `docs(type?)` → shape / edge / direction schema
  - Async variants: `render_async`, `info_async`, `docs_async`
  - `save(png_bytes)` hook — override to control PNG handling
- `DiagramEditor` — not exposed in Python package (JS only)
- CLI: `diagramdsl serve`, `diagramdsl token`, `diagramdsl info`
- Docker: multi-stage `Dockerfile` + `docker-compose.yml`
- Full test suite: `test_auth`, `test_server`, `test_client`
