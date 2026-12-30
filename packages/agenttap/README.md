# agenttap

One CLI over coding agent CLIs (`claude`, `pi`, `agy`), for you and for agents. On
a TTY `run` shows live progress (rendered messages, tool lines, cost); piped,
it prints only the final answer. Sessions live in
`${XDG_STATE_HOME:-~/.local/state}/agenttap/sessions/`. Source:
`packages/agenttap/src/`. Agents learn it from the `agenttap` skill
(`~/.agents/skills/agenttap/SKILL.md`).

```sh
agenttap run "fix the failing test"            # live progress, claude
agenttap run -a pi "fix the failing test"      # pi, its default model
agenttap run -a pi -m omniroute/desktop-free "fix the failing test"
agenttap run -q -C ~/repo "summarize the repo" # final answer only
agenttap run -r <id> "continue"                # resume headless
agenttap send [<id>] "use barrel exports"      # steer a running session live (-m/-e to switch model/effort)
agenttap ls                                    # sessions of the last 7 days, --full for all, --all adds serve's
agenttap ls --json                             # the same as a JSON array of metadata, newest first
agenttap ls --via serve                        # only the OpenAI-compatible API's sessions
agenttap watch                                 # follow the latest running session
agenttap attach <id>                           # take it over interactively
agenttap last <id>                             # last agent message
```

Take over a running session from its `run` view: `ctrl+t` stops the headless
run and resumes the same session in the agent's TUI, which starts by
continuing the interrupted task (`esc` there stops it to steer). Inside the TUI, `ctrl+z`
detaches back to the progress view while the TUI keeps working (it runs under
`dtach`); the view then follows what the TUI does. `ctrl+t` attaches again. When the agent finishes its
turn while you are detached, the TUI is closed and the run ends with its
last message, like a headless run. When you exit the TUI yourself, pick
`c` to continue headless or `d` to finish with its last message. `--json`
shows progress (and takes the keys) on stderr when stderr is a TTY or with
`--verbose`, so a script can read the JSON while you watch.

Pick the agent with `-a/--agent` (`claude`, `pi` or `agy`, default `claude`); `-m`
defaults to that agent's model (`claude-opus-5-6` for claude, `gemini-4-neon` for agy). Resumed runs (`-r`), `attach` and `last` use
the session's own agent, so they need no `-a`.

`--no-tools` runs the agent with no tools at all (built-in, MCP,
extensions), so it only answers: `--tools "" --strict-mcp-config` for
claude, `--no-tools` for pi, and a direct answer instruction for agy. It applies to that run only, not to `-r` or
`attach`. An adapter declares it with `noToolsFlags`; agents without it
refuse `--no-tools`.

`--system-file <f>` replaces the agent's system prompt with the file's text:
`--system-prompt-file` for claude, `--system-prompt` for pi. An adapter
declares it with `systemPromptFlags`; for agents without it the text goes
at the top of the prompt. Per run, like `--no-tools`.

`--image <f>` (repeatable, png/jpeg/gif/webp, at most 20, 5 MiB base64
each) attaches images to the prompt, which may then be empty. They reach
the model without any tool, so they work with `--no-tools`: claude gets a
`--input-format stream-json` user message with base64 image blocks, pi gets
`@<file>` arguments it reads itself. An adapter declares it with `images`;
agents without it (such as `agy`, which lacks an `--image` CLI flag and only accepts
text in `stream-json`) refuse `--image`. Only the first attempt sends them, not
a handback.

Adapters pass the prompt on stdin, never as an argument: Linux caps one
argv string at 128 KiB.

`-e/--effort` (`low`, `medium`, `high`, `xhigh`, `max`) maps to the agent's
own flag: `--effort` for claude and agy, `--thinking` for pi. Unset, the agent uses
its own setting. The session keeps it for `-r` and `attach`; `-r` with
`-e` or `-m` changes it for the rest of the session.

When the agent fails, `--json` adds `error` with the agent's own error text
(for claude e.g. its usage-limit message) instead of only an exit code. A
claude result marked as an error fails the run even when claude exits 0.

`--sandbox <permissive|strict|off>` isolates agent runs with bubblewrap (`bwrap`):
- `permissive` (default for `run` & `attach`): read/write filesystem access, but
  shields sensitive directories (`~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.kube`, browser
  profiles/cookies, `~/.netrc`, `~/.git-credentials`) using empty `tmpfs` mounts so credentials cannot be read or leaked.
- `strict` (default for `serve`): root `/` is mounted read-only, `/tmp` is a clean `tmpfs`,
  sensitive directories (`~/.ssh`, credentials, keys) are masked with `tmpfs`/`/dev/null`,
  `$XDG_RUNTIME_DIR` is unmounted, and `cwd` is an isolated temporary scratch folder (`tmpfs`).
  Transient agent state is kept on ephemeral tmpfs while credentials remain read-only.
  Strict mode fails closed: it refuses to run if `bwrap` is missing.
  (Residual risk: network access is retained so agent CLIs can reach their model APIs).
- `off`: disables sandboxing.
Can also be set with `AGENTTAP_SANDBOX=permissive|strict|off`.

Env: `CLAUDE_FLAGS` (default `--permission-mode auto`), `CLAUDE_CMD` (default
`sessiontap claude`), `PI_FLAGS` (default none; `--approve` trusts
project-local files), `PI_CMD` (default `sessiontap pi`), `AGY_FLAGS` (default
`--dangerously-skip-permissions`), `AGY_CMD` (default `sessiontap agy`), `AGENTTAP_DTACH`
(dtach binary, set by the package; default `dtach` on PATH), `AGENTTAP_SANDBOX`
(default `permissive` for run, `strict` for serve).

To add an agent, implement `Adapter` (`src/adapters/types.ts`, emits
normalized events) in `src/adapters/<name>.ts` and register it in
`src/adapters/index.ts`. Two prompts in `packages/agenttap/prompts/` do this
with agenttap:

```sh
# 1. in the agent CLI's source repo: writes <cli>_adapter_report.md there, prints its path
report=$(agenttap run -q -C ~/src/codex - < packages/agenttap/prompts/extract-adapter-info.md)
# 2. here: write the adapter from the report
cat packages/agenttap/prompts/write-adapter.md "$report" | agenttap run -
```

## Change the defaults

- Agent (`run` without `-a`, `serve` without an agent in `model`):
  `DEFAULT_AGENT` in `src/adapters/index.ts`.
- An agent's model: `defaultModel` in `src/adapters/<agent>.ts`.
- Then update the defaults named in this README and `skill/SKILL.md`.

Related: [openspec-pipeline preset](../openspec-pipeline/README.md#change-the-defaults),
[server model list](../../modules/nixos/services/ai/agenttap-server/README.md#change-the-defaults).

## OpenAI-compatible server

`agenttap serve` speaks `/v1/chat/completions` and `/v1/models`, so chat GUIs
(open-webui, desktop clients, editors) and programs (wosarcher) can talk to
the agents. Each request is one `agenttap run --json` in the `-C` directory
(default: current).

```sh
agenttap serve --port 20940 -C ~/work --api-key-file ~/.config/agenttap/api-key \
  --models 'claude/claude-sonnet-5-6,pi/omniroute/desktop-free'
```

- Model ids are `<agent>/<model>`. A bare agent name uses that agent's default
  model, any other bare name is a claude model (`claude-sonnet-5-6`), and a
  request without `model` gets claude with its default model.
- Auth: `/v1/*` needs `Authorization: Bearer <key>`, the key coming from
  `--api-key-file` or `AGENTTAP_API_KEY`; without either serve refuses to
  start unless given `--no-auth`. `/health` is open.
- No tools by default: every run gets `--no-tools`, so a prompt (a chat, or
  web text a program forwards) cannot drive tools in the `-C` directory.
  `--tools` turns them on; `--tool-events` then streams tool calls.
- External harness tools: supports standard OpenAI `tools`, `tool_choice`, and
  `parallel_tool_calls` via prompt-emulated tool calling. When a request includes
  `tools`, the agent's built-in tools are strictly disabled (`--no-tools`, and for
  agy an unconditional PreToolUse deny hook in strict sandbox), and tool calls
  are emitted with `finish_reason: "tool_calls"`. Harnesses can feed back
  `role: "tool"` results in multi-turn loops. Tool mode runs statelessly.
- System messages replace the agent's system prompt (`--system-file`), so
  the agent answers as the caller's prompt says, not as a coding agent.
  The rest of the history is flattened into one prompt.
- Images: `image_url` parts of the last user message go to `run --image`;
  only base64 `data:` URLs are accepted (fetching a URL from this machine
  would be an SSRF risk). Earlier turns' images become `[image]` in a
  flattened history. Agents without image support get a 400.

- Model ids are `<agent>/<model>`, split at the first `/`
  (`pi/omniroute/desktop-free` is pi with `omniroute/desktop-free`). A bare
  `<agent>` uses its default model. `--models` only fills `/v1/models`.
- `reasoning_effort` (or `reasoning.effort`) maps to `-e`; `none`, `minimal`
  or unset keep the agent's own setting.
- Multi-turn: a request whose history (up to the last user message) matches
  a previous reply resumes that session with only the new message; otherwise
  a new session starts with the history flattened into one prompt. The map
  lives in `${XDG_STATE_HOME:-~/.local/state}/agenttap/serve-conversations.json`;
  entries older than 30 days are dropped. Every chat is a normal session
  marked as started by serve: `agenttap ls --via serve` lists only them,
  `agenttap ls --all` mixes them in tagged `[serve]`, `watch` and
  `attach` work on them.
- `stream: true` sends each agent message as it lands (not token by token);
  `--tool-events` adds tool calls as `_> label_` lines.
  `stream_options.include_usage` adds the usage chunk before `[DONE]`.
- `usage` holds the run's tokens (cached prompt tokens included) when the
  agent reports them.
- Closing the request stops the run.

## Use from an agent

`skill/SKILL.md` teaches an agent to delegate a task with `agenttap run` and read
only the final answer. It is linked into `~/.claude/skills` and
`~/.pi/agent/skills` when `_custom.programs.ai-agents.enableSkills` is on. The
skill sets `disable-model-invocation: true`, so it never enters the agent's
context until you call it:

```text
/agenttap <task>          # Claude Code
/skill:agenttap <task>    # pi
```

Name the agent, model or directory in the task if needed, e.g.
`/agenttap ask pi in ~/src/foo why the build fails`.
