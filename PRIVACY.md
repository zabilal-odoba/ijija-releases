<!-- Generated from internal/privacy by `make privacy-doc`. Do not edit. -->

# Privacy

Ijija has no servers. Your code leaves your machine only to the AI provider you already use, and only what the task at hand needs. This page lists every place Ijija's own code sends anything over the network. `ijija doctor --privacy` prints the same list with what is on for you. A test fails the build if the code names a network destination that is not on this list.

## Outbound destinations

### Your forge (GitHub, GitLab, Bitbucket) and git remote

- **Host:** `api.bitbucket.org`, `api.github.com`, `gitlab.com`
- **When:** Reviewing a PR: git fetch, PR details, CI status, posting the review you finish. GitHub and GitLab go through your own gh and glab logins, or, when that CLI is not installed and IJIJA_FORGE_TOKEN is set, straight to the forge's API (api.github.com, gitlab.com, or your own server's host). Bitbucket Cloud goes to its API with your token.
- **Sends:** The PR number, your review text and comments, and what git needs to fetch. Local reviews (branches, ranges, -wip) contact nothing.
- **Off:** Review local refs instead of a PR number.

### Your AI agent CLI (Claude Code or Codex)

- **When:** AI is on and an agent is installed and logged in. Ijija runs it as a program on your machine; it talks to its own provider under your existing plan.
- **Sends:** The prompt for the task at hand: the diff of the group or line in question, nearby code, your question, and repository guidance (REVIEW.md, CODEOWNERS). Secret-looking files are never sent.
- **Off:** -no-llm, or `agent: "none"` in the config.

### Anthropic API

- **Host:** `api.anthropic.com`
- **When:** ANTHROPIC_API_KEY (or the variable named by apiKeyEnv) is set. API providers come after any agent CLI and are used when it is missing or fails.
- **Sends:** The same prompts as the agent CLI.
- **Off:** Unset the key, or `apiProvider` to another provider.

### OpenAI API

- **Host:** `api.openai.com`
- **When:** OPENAI_API_KEY is set; used after the providers above.
- **Sends:** The same prompts as the agent CLI.
- **Off:** Unset the key.

### Google Gemini API

- **Host:** `generativelanguage.googleapis.com`
- **When:** GEMINI_API_KEY is set; used after the providers above.
- **Sends:** The same prompts as the agent CLI.
- **Off:** Unset the key.

### OpenRouter API

- **Host:** `openrouter.ai`
- **When:** OPENROUTER_API_KEY is set; used after the providers above.
- **Sends:** The same prompts as the agent CLI.
- **Off:** Unset the key.

### Ollama on this machine

- **Host:** `localhost:11434`
- **When:** When AI starts and no apiProvider is set: one request to localhost to see if Ollama is running; prompts only if it is used. Nothing leaves this machine.
- **Sends:** The same prompts as the agent CLI.
- **Off:** -no-llm, `llmVia: "agent"`, or a set `apiProvider`.

### A custom OpenAI-compatible endpoint

- **When:** `apiProvider: "custom"` with `apiBaseURL` set by you.
- **Sends:** The same prompts as the agent CLI, to the URL you set.
- **Off:** Remove apiBaseURL.

### GitHub releases API (update check)

- **Host:** `api.github.com`
- **When:** At most once a day when an interactive review starts, and in `ijija update` and `ijija doctor`. Never in CI, -json, -sarif, inbox or mcp.
- **Sends:** One GET for the latest release, with only the user agent ijija/<version>.
- **Off:** IJIJA_NO_UPDATE_CHECK=1, or `updateCheck: false`.

### Telemetry endpoint (opt-in)

- **When:** Only after you turn it on with `ijija telemetry on`. The host is set when the release is built and shown by `ijija telemetry status`.
- **Sends:** Typed usage events listed in docs/TELEMETRY.md: counts, durations, error kinds and crash stacks of Ijija frames only. Never code, paths, repository names, prompts or answers.
- **Off:** Off by default; `ijija telemetry off`, IJIJA_TELEMETRY=0 or DO_NOT_TRACK=1.

### The web view (this machine)

- **Host:** `127.0.0.1`
- **When:** -web or -phone. It listens on 127.0.0.1 unless you pass -web-listen, or runs your own phoneTunnel command.
- **Sends:** The review to your own browser, behind a one-time token.
- **Off:** Do not pass -web or -phone.

### Filing a bug report

- **When:** Only `ijija bug --issue`, after you read the bundle and type yes. Filed with your gh login on the releases repository.
- **Sends:** The scrubbed bundle you were shown: no code, paths or repository names.
- **Off:** Do not pass --issue; the bundle stays a local file.

## Never contacted

Ijija's own code names these hosts only in links it shows you and schema identifiers in files it writes (git and gh reach github.com as part of your forge, above): `git-scm.com`, `cli.github.com`, `github.com`, `json.schemastore.org`, `platform.claude.com`. The secret scanner looks for `hooks.slack.com` URLs in added lines, because they are secrets; it never visits them.

## What stays on your machine

- Review state, review memory, caches and logs live under your config and cache directories and inside the repository's `.git` folder.
- Logs never hold code, diff text, prompts, answers, keys or tokens.
- API keys are read from the environment only. Ijija never stores them and never reads `.env` files.
- Secret-looking files (`.env*`, `*.pem`, `*.key`, `id_rsa*`, `credentials*`, `*.tfstate*` and the like, plus `secretPaths` in the config) are never sent to a model, and secret-looking values on added lines are redacted before anything is sent.
- Programs Ijija runs (git, gh, glab, agent CLIs) get a minimal environment: only what each one needs.
