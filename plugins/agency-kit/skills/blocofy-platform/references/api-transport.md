# Errors and repeats

The CLI and the MCP tools do the transport. What is left for the agent is
reading the answer.

- Validation: `validation_failed` with `details[{field,label,message}]` —
  invalid field types are rejected loudly, never silently coerced (exception:
  relation values, see `binding.md`).
- Conflicts: a duplicate slug + locale, a write to the live theme without
  `allow_live`, deleting a collection that still has entries, or a stale
  `expected_version` (`current_version` names the new one: read, merge, send
  again).
- Plan limits: `quota_exceeded`, or a message that names the limit. Repeating
  does not help; tell the person.
- Intermittent `502/504` under load: for calls that are safe to repeat (reads,
  updates of a known record), retry 2–3 times with a short backoff. A create is
  different: the first call may have succeeded. After a failed create, list or
  read first and repeat it only if nothing was created. `start_theme_work` is
  safe to repeat with the same `idempotency_key`. An upload is never repeated
  blind (`media.md`).
- Checking the site's own **public** pages: plain `curl` works; some HTTP
  libraries' default signatures are blocked at the edge.
