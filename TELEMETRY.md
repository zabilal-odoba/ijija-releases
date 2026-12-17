# Telemetry events

Generated from `internal/telemetry/events.go` by `make telemetry-doc`. Do not edit by hand.

Telemetry is off unless you turn it on. Every event also carries the common properties: `$lib`, `$lib_version`, `$session_id`, `$geoip_disable` (always true), `$ip` (always null), `version`, `commit`, `os`, `arch`, `install_method`, `schema_version`, `ui`, `tty_cols_bucket`; and `$set.forge_login` only if you also turned identity on.

Policy version: 1. Schema version: 1.

## `app_started`

| Property | Type | Meaning |
| --- | --- | --- |
| `command` | string | subcommand: review, doctor, inbox, mcp, ... |
| `flags` | list of string | names of flags used, never their values |
| `first_run` | bool | first run on this machine |

## `consent_changed`

| Property | Type | Meaning |
| --- | --- | --- |
| `usage` | bool | usage events on |
| `identity` | bool | forge login attached |
| `policy_version` | int | consent policy version agreed to |

## `plan_built`

| Property | Type | Meaning |
| --- | --- | --- |
| `target_kind` | string | pr, branch, range, wip |
| `forge` | string | github, gitlab, bitbucket, none |
| `files_bucket` | string | changed files, bucketed |
| `lines_bucket` | string | changed lines, bucketed |
| `languages` | list of string | languages present, from the fixed language list |
| `groups_bucket` | string | groups, bucketed |
| `tier` | string | LOW, MED, HIGH, CRITICAL |
| `stage_ms` | struct | time per planning stage |
| `stage_ms.git` | string | duration bucket |
| `stage_ms.diff` | string | duration bucket |
| `stage_ms.index` | string | duration bucket |
| `stage_ms.group` | string | duration bucket |
| `stage_ms.risk` | string | duration bucket |

## `review_opened`

| Property | Type | Meaning |
| --- | --- | --- |
| `target_kind` | string | pr, branch, range, wip |
| `is_rereview` | bool | saved state existed for this target |

## `review_closed`

| Property | Type | Meaning |
| --- | --- | --- |
| `target_kind` | string | pr, branch, range, wip |
| `units_read_pct` | string | share of units read: 0, 1-25, 26-50, 51-75, 76-99, 100 |
| `minutes` | string | session length bucket |
| `groups_read_in_order` | bool | groups were read in plan order |

## `group_read`

| Property | Type | Meaning |
| --- | --- | --- |
| `position` | int | 1-based position in the plan |
| `tier` | string | group tier |
| `role` | string | core, api, caller, migration, config, ci, tests, docs, deps, skim |
| `units_bucket` | string | units in the group, bucketed |
| `seconds` | string | time spent, bucketed |
| `in_plan_order` | bool | read when it was the next group in order |

## `ask_shown`

| Property | Type | Meaning |
| --- | --- | --- |
| `kind` | string | question, concern, nit |
| `source` | string | model or rule |
| `confidence` | string | high, medium, low |
| `verified` | bool | passed strict verification |
| `dismiss_reason` | string | wrong, not_important, already_handled, other (dismissals only) |

## `ask_accepted`

| Property | Type | Meaning |
| --- | --- | --- |
| `kind` | string | question, concern, nit |
| `source` | string | model or rule |
| `confidence` | string | high, medium, low |
| `verified` | bool | passed strict verification |
| `dismiss_reason` | string | wrong, not_important, already_handled, other (dismissals only) |

## `ask_dismissed`

| Property | Type | Meaning |
| --- | --- | --- |
| `kind` | string | question, concern, nit |
| `source` | string | model or rule |
| `confidence` | string | high, medium, low |
| `verified` | bool | passed strict verification |
| `dismiss_reason` | string | wrong, not_important, already_handled, other (dismissals only) |

## `ask_dropped`

| Property | Type | Meaning |
| --- | --- | --- |
| `reason` | string | verification rule id, e.g. VER-01 |

## `discuss_started`

| Property | Type | Meaning |
| --- | --- | --- |
| `anchor_kind` | string | ask, unit, lines |
| `provider_kind` | string | claude-code, codex, anthropic, openai, gemini, openrouter, ollama, custom |

## `discuss_answered`

| Property | Type | Meaning |
| --- | --- | --- |
| `provider_kind` | string | provider kind |
| `latency_ms` | string | time to full answer, bucketed |
| `tool_calls` | string | tool calls used, bucketed |
| `outcome` | string | ok, error, cancelled |

## `fix_proposed`

| Property | Type | Meaning |
| --- | --- | --- |
| `applies_cleanly` | bool | passed git apply --check |
| `as_suggestion` | bool | kept as a forge suggestion |

## `fix_applied`

| Property | Type | Meaning |
| --- | --- | --- |
| `applies_cleanly` | bool | passed git apply --check |
| `as_suggestion` | bool | kept as a forge suggestion |

## `fix_undone`

| Property | Type | Meaning |
| --- | --- | --- |
| `applies_cleanly` | bool | passed git apply --check |
| `as_suggestion` | bool | kept as a forge suggestion |

## `ai_request`

| Property | Type | Meaning |
| --- | --- | --- |
| `task` | string | AIT task id, e.g. AIT-01 |
| `provider_kind` | string | provider kind |
| `outcome` | string | ok, error, timeout, cancelled, invalid_output |
| `latency_ms` | string | bucketed |
| `tokens_in` | string | bucketed, when the provider reports it |
| `tokens_out` | string | bucketed, when the provider reports it |
| `cache_hit` | bool | served from the local AI cache |

## `ai_fallback`

| Property | Type | Meaning |
| --- | --- | --- |
| `from` | string | provider kind |
| `to` | string | provider kind or none |
| `reason_code` | string | not_logged_in, usage_limit, crash, timeout, readonly_unverified |

## `review_finished`

| Property | Type | Meaning |
| --- | --- | --- |
| `verdict` | string | comment, approve, request_changes, none |
| `comments_bucket` | string | bucketed |
| `suggestions_bucket` | string | bucketed |
| `posted` | bool | posted to the forge |
| `handoff` | string | none, agent, markdown, file |

## `view_opened`

| Property | Type | Meaning |
| --- | --- | --- |
| `web` | bool | browser view |
| `phone` | bool | phone handoff |
| `narrow` | bool | narrow layout |

## `doctor_run`

| Property | Type | Meaning |
| --- | --- | --- |
| `checks` | map of string to string | check id to pass, warn or fail |

## `setting_changed`

| Property | Type | Meaning |
| --- | --- | --- |
| `key` | string | config key name only |

## `update_notice_shown`

| Property | Type | Meaning |
| --- | --- | --- |
| `behind_by` | string | patch, minor, major |

## `perf_sample`

| Property | Type | Meaning |
| --- | --- | --- |
| `keypress_p95_ms` | string | bucketed |
| `render_p95_ms` | string | bucketed |

## `error`

| Property | Type | Meaning |
| --- | --- | --- |
| `code` | string | stable error id, e.g. forge.not_found; never a message |
| `package` | string | Ijija package that raised it |
| `recoverable` | bool | the run continued |

## `crash`

| Property | Type | Meaning |
| --- | --- | --- |
| `panic_type` | string | Go type of the panic value, or the runtime error kind |
| `goroutine` | string | name of the goroutine |
| `frames` | list of struct | Ijija frames only: no arguments or values |
| `frames[].func` | string | Ijija function name |
| `frames[].file` | string | file base name |
| `frames[].line` | int | line number |

## `telemetry_dropped`

| Property | Type | Meaning |
| --- | --- | --- |
| `count` | int | events dropped |
| `reason` | string | queue_full, expired, oversize |

