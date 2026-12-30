# openspec-pipeline

Runs `apply -> sync -> archive` for OpenSpec changes, one fresh headless agent
session per step, committing between steps. Works for you on a terminal and
for agents headless. Source: `packages/openspec-pipeline/src/`. Agents learn
it from the `openspec-pipeline` skill (`skill/SKILL.md`, install to
`~/.agents/skills/openspec-pipeline/SKILL.md`).

```sh
openspec-pipeline export-formats-quality-config inspector-redesign
openspec-pipeline --preset claude --gate 'npm test' my-change
openspec-pipeline --preset agy --apply-effort high my-change
openspec-pipeline --send "Use postgres instead of sqlite" my-change
openspec-pipeline --help
```

## Steps

| Step    | Commit                     | Paths                  |
| ------- | -------------------------- | ---------------------- |
| apply   | `feat: <change>`           | everything but `openspec/` |
| sync    | `feat: spec sync <change>` | `openspec/specs`       |
| archive | none                       |                        |

After apply, `--gate <cmd>` commands (repeatable) must pass before the commit.

Re-run the same command to resume after `ctrl+c`, a usage limit, a crash,
power cut or network loss. Progress comes from git and the filesystem, never
from a state file: an existing `feat: spec sync <c>` commit skips to archive,
an existing `feat: <c>` commit skips to sync, a missing `openspec/changes/<c>`
means already archived.

The step it stopped in continues in the same agent session, so the agent
keeps its context: when the newest `agents` session of that step and change
in this repository failed (`ctrl+c`, usage limit, crash) after the agent
replied at least once, the re-run resumes it (`agents run -r`) and tells it
to continue. `--fresh` starts new sessions instead. Without such a session,
uncommitted code from an interrupted apply is handed to a new apply agent to
check and continue.

A resumed step uses this run's `--<step>-model` and `--<step>-effort`, so
stop it and re-run with other values to change them midway:

```sh
openspec-pipeline my-change                       # ctrl+c during apply
openspec-pipeline --apply-effort xhigh my-change  # same apply session, xhigh
```

## When apply needs attention

The apply agent ends with `PIPELINE_STATUS: DONE` or
`PIPELINE_STATUS: NEEDS_INPUT`. The pipeline then reads `tasks.md`. Open tasks
that mention `manual`, `smoke` or `visually` never block. Apply needs
attention when the agent asks for input, when non-manual tasks stay open, or
when more than `--max-open` (default 5) tasks stay open. `--on-input` picks
what happens:

- `ask` (default on a TTY): up to `--max-open` non-manual tasks open, it asks
  `[y]continue [i]nteract [q]uit`. More, or the agent needs input, it hands
  you the apply session in the claude TUI. Exit the TUI to re-check.
- `stop` (default without a TTY): exits 3 with a report (session id, open
  tasks, the agent's last message). Continue with `--resume <id> --answer
  "<reply>"` and the same changes.
- `auto`: resumes the apply session headless and tells the agent to decide by
  itself, up to `--auto-tries` times (default 2), then acts like `stop`.

```sh
openspec-pipeline --on-input stop a b c          # exit 3 at the first blocker
openspec-pipeline --resume 1f3c --answer "use postgres" a b c
openspec-pipeline --on-input auto --json a b c 2>pipeline.log
```

## Headless and `--json`

Without a TTY, steps get no stdin and no live progress: `agents` prints only
`session: <id>` to stderr. `--json` moves the logs to stderr and prints one
line on stdout:

```json
{"status":"needs_input","done":["a"],"change":"b","step":"apply","session":"1f3c...",
 "reason":"agent needs input","openTasks":["- [ ] 2.1 ..."],"message":"Which DB? ..."}
```

`status` is `done`, `needs_input` or `failed` (with `reason`). `done` lists
the changes finished in this run. When a step's agent failed, `session` is
its session (the one a re-run resumes) and `message` the agent's error; a
usage or rate limit gives `reason: "usage_limit"`:

```json
{"status":"failed","done":[],"change":"b","step":"apply","session":"f8ad...",
 "reason":"usage_limit","message":"agent failed (session f8ad...): You've hit your session limit · resets 3:30pm"}
``` Exit codes: 0 done, 1 failed or quit, 3
needs input.

## Takeover

Each step runs through the `agenttap` CLI (`packages/agenttap/`). On a TTY, `ctrl+t`
takes a running step over in the agent's TUI (claude, agy), which continues the
step (`esc` stops it to steer). `ctrl+z` inside the TUI detaches back to the
progress view while it keeps working; `ctrl+t` attaches again. When the agent
finishes while you are detached, the step ends and the pipeline goes on. Exit
the TUI yourself, then `c` continues headless or `d` finishes the step. `agents
ls` lists the step sessions. For a headless run, follow a step with `agents watch
<id>` or take it over with `agents attach <id>` from another terminal.

## Use from an agent

`skill/SKILL.md` teaches an agent to run the pipeline, read its JSON result and
answer or relay the apply agent's questions. It is linked into
`~/.claude/skills` and `~/.pi/agent/skills` when
`_custom.programs.ai-agents.enableSkills` is on. The skill sets
`disable-model-invocation: true`, so it never enters the agent's context until
you call it:

```text
/openspec-pipeline <change>...          # Claude Code
/skill:openspec-pipeline <change>...    # pi
```

Add instructions after the changes in plain words, e.g. `run unattended`
(`--on-input auto`) or `gate with 'npm test'` (`--gate 'npm test'`). Do not
edit the repository while it runs.

## Presets and Models

Presets set the agent, models, and efforts for all steps at once. The default
preset is configured in Nix via `defaultPreset` (default: `claude`), and can be
overridden by the `OPENSPEC_PIPELINE_PRESET` environment variable or `--preset`.

| Preset   | Agent    | Step    | Model                 | Effort   |
| -------- | -------- | ------- | --------------------- | -------- |
| `agy`    | `agy`    | apply   | `gemini-4-neon`    | `medium` |
|          |          | sync    | `gemini-4-neon`    | `medium` |
|          |          | archive | `gemini-4-hydrogen`    | `low`    |
| `claude` | `claude` | apply   | `claude-opus-5-6`     | `medium` |
|          |          | sync    | `claude-opus-5-6`     | `medium` |
|          |          | archive | `claude-sonnet-5-6`   | `low`    |

### Change the defaults

- Preset: `defaultPreset` in `default.nix` (what the installed command uses)
  and the `DEFAULT_PRESET_NAME` fallback in `src/agenttap.ts` (running from
  source). Keep both equal.
- A preset's agent, models or efforts: `PRESETS` in `src/agenttap.ts`. For a
  new preset, also add its name to `completions/_openspec-pipeline`.
- Then update the default and the table above.

Related: [agenttap agent and models](../agenttap/README.md#change-the-defaults).

### Override per run

Individual models and efforts can still be overridden with flags:

- `--apply-model <m>`, `--sync-model <m>`, `--archive-model <m>`
- `--apply-effort <e>`, `--sync-effort <e>`, `--archive-effort <e>`
- `-a, --agent <a>` overrides the agent CLI directly

Effort goes through `agents run --effort`: `low`, `medium`, `high`, `xhigh`,
`max`.

Env:
- `AGENTTAP_CMD`: agenttap binary path (set by the package).
- `OPENSPEC_PIPELINE_PRESET`: default preset name (`agy` or `claude`).
