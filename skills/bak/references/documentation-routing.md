# Current Documentation Routing

## OpenAI and Codex

Use `$openai-docs` — only when that connector is present and authorized in
the current session — and its official-source route for OpenAI products,
APIs, models, and Codex behavior. Do not send OpenAI product questions
through Context7 when the official Codex manual or OpenAI developer
documentation owns the answer. Without the connector, fall back to the
official web documentation directly.

## Other developer technologies

Use `$find-docs`, then use the `ctx7` CLI for every library, framework, SDK,
API, CLI tool, or cloud-service question, including syntax, configuration,
migrations, setup, library-specific debugging, and CLI usage.

Do not use Context7 for refactoring, scripts written from scratch, business
logic debugging, code review, or general programming concepts.

1. Resolve the official library name:

   ```bash
   ctx7 library <name> "<full user question>"
   ```

2. Select the best `/org/project` result by exact name, relevant description,
   snippet count, High/Medium source reputation, and benchmark score. Retry with
   an alternate official name or sharper query only when results are wrong.
3. Fetch the documentation:

   ```bash
   ctx7 docs <libraryId> "<full user question>"
   ```

Use `/org/project/version` for version-specific documentation. Resolve first
unless the user supplied a valid `/org/project` ID. Run at most three Context7
commands per question and never include secrets or credentials in queries.

If a network-blocked environment reports DNS, `ENOTFOUND`, host-resolution,
or fetch failures, rerun that specific command with network access and say
so. On quota errors, tell the user and suggest `ctx7 login` or
`CONTEXT7_API_KEY`; do not silently answer from model memory.
