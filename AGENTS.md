# docs-download — Agent Instructions

## Overview

A documentation scraper that discovers every page of a documentation site and downloads it as local Markdown. One package per supported platform, one console script per platform, all built on the shared `src/docs_download/` core.

- Layout: `src/<platform>_download/` holds one package per platform (`cli.py` and `scraper.py` per package), `src/docs_download/` holds the shared core, `docs/` and `pancakeswap/` hold the checked-in output.
- Tooling: `uv` for the environment, `ruff` for lint and format, `pytest` reserved for the test suite that still has to be written.
- Instruction source: this file is the single source of truth for the repository.

## Non-negotiables

- Surgical edits only: every changed line must trace to the request. No drive-by refactors, no reformatting untouched code, no deleting pre-existing dead code (mention it instead).
- Fix root causes. Never silence a warning, weaken a check, or patch a symptom to make a gate pass.
- Never report completion while a `just` gate below fails. Report the failure verbatim and stop.
- Stop and ask when a request is ambiguous, conflicts with existing conventions, or requires credentials, publishing, or destructive operations.
- When a correction reveals a missing rule, add one specific rule here ("always X for Y", never "be careful with Y"); delete rules that never catch real errors.

## Scope

- `src/<platform>_download/` holds one platform. A new platform gets a new package with its own `cli.py` and `scraper.py`, and its own console script in `pyproject.toml`.
- `src/docs_download/` holds the shared core: the scraper base class, the configuration dataclass, the URL normalization, and the download pipeline.
- The `docs/` and `pancakeswap/` directories hold checked-in output. Never regenerate them as part of an unrelated change.
- English only in code, comments, docs, and commit messages.

## Execution

- Parallelize aggressively: dispatch subagents for independent research, exploration, and implementation.
- NEVER use `git worktree`. Edit the current branch in place.
- A new scraper needs a test before it is considered done. The repository has no test suite yet, so create `tests/` and update the `just test` recipe in the same change.

## Verification loop

After each feature or bug fix, in order; any failure means the task is not done:

```bash
just format
just lint
just build
```

`just test` currently reports that the suite is missing. Run it once the test suite exists.

## uv rules

- Never hand-edit dependency versions in `pyproject.toml`. Runtime deps: `uv add <package>`; dev deps: `uv add --group dev <package>`.
- Always execute code through `uv run`. Commit `uv.lock`; install everything with `uv sync --all-groups`.
- `uv lock --upgrade` refreshes pins; never edit `uv.lock` by hand.

## Dependency choices

Preferred defaults: httpx, orjson, msgspec, click, polars, anyio, structlog, pydantic.

- HTTP: `httpx` with `h2`; never `requests` and `aiohttp`.
- HTML: `beautifulsoup4` for parsing, `markdownify` or `html2text` for conversion; never a hand-rolled tag stripper.
- JSON: `orjson` over stdlib `json` and `ujson`.
- Browser rendering: `playwright` only for the platforms that need it; a static site never opens a browser.
- Forbidden by default: `requests`, `pandas`, `print()` for logging and diagnostics.

## Code conventions

- Python 3.10 or newer, `uv` as the package manager, a 100-character line limit, double quotes, 4-space indent.
- Full type annotations on every public function; `X | None` unions, never `Optional` and never `Union`.
- Import order: standard library, then third-party, then local, each group alphabetized and separated by a blank line.
- Naming: PascalCase for classes, snake_case for functions and variables, a leading underscore for private methods, UPPER_SNAKE_CASE for constants.
- Configuration and data structures use `dataclasses`; the shared `ScraperConfig` shape stays stable across the platform packages.
- Errors: raise a typed domain error such as `ScrapingError` and chain the cause with `from`. Never swallow a failure with a bare `except`.
- Async: `asyncio` with a bounded `asyncio.Semaphore`, an `httpx.AsyncClient` per run, and `asyncio.wait_for` for every network timeout. Never block the event loop with a synchronous request.
- Docstrings: a triple-quoted docstring on every public function, class, and module.
- CLI: `click` for the interface, `rich` for the output, a sensible default for every option, help text on every option, and a `KeyboardInterrupt` handler for a graceful shutdown.
- Ruff runs the `E`, `W`, `F`, `I`, `B`, `C4`, and `UP` rules; `E501`, `B008`, and `C901` are disabled.

## Architecture patterns

- Separate configuration from implementation: every scraper takes a dataclass and returns a result, it never reads global state.
- Use composition over inheritance; a platform package wires the shared pieces together.
- Keep each scraper focused on a single platform and a single responsibility.

## Data flow

1. Parse and validate the configuration.
2. Discover the URLs, through `mint.json`, a sitemap, an API category tree, or HTML navigation.
3. Filter and deduplicate the URLs.
4. Download the content concurrently.
5. Process the images and rewrite the references.
6. Validate and save the files.
7. Report the statistics.

## Security

- Validate every URL so a path traversal cannot escape the output directory.
- Sanitize and normalize every file path before writing.
- Set an explicit timeout on every request.
- Never log sensitive data.

## Running the application

```bash
just run                       # show the help of one console script
uv run mintlify-download --help
uv run gitbook-download --help
uv run mkdocs-download --help
uv run readme-download --help
uv run docusaurus-download --help
uv run stoplight-download --help
uv run bitget-download --help
uv run htx-download --help
```

## Testing

The repository has no test suite yet. When you add one:

- Put the tests under `tests/`, one file per platform package.
- Use `pytest` fixtures for setup and teardown, `pytest.raises` for exceptions, and `pytest.approx` for floats.
- Update the `just test` recipe to run the suite, then add `just test` to the verification loop above.
- Mark a test that needs the network with `@pytest.mark.network` so the default run stays offline.
