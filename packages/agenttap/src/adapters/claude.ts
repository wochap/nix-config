// Adapter: Claude Code (`claude` CLI).
//
// Env:
//   CLAUDE_FLAGS="..."   permission flags (default "--permission-mode auto")
//   CLAUDE_CMD="..."     launcher (default "sessiontap claude", see launch.ts)

import { appendFileSync, existsSync, readdirSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { readImage } from "../image";
import { wrapCommand } from "../sandbox";
import { track } from "../term";
import { launcher } from "./launch";
import type { Adapter, Effort, Event, RunOptions } from "./types";

const cmd = launcher("claude");
const permFlags = (process.env.CLAUDE_FLAGS ?? "--permission-mode auto").split(/\s+/).filter(Boolean);
// Normalized effort to claude's --effort levels. Effort is only ever a flag:
// unlike agy's catalog, claude has no "<model>-high" ids and rejects them.
const EFFORT: Record<Effort, string> = { low: "low", medium: "medium", high: "high", xhigh: "xhigh", max: "max" };
const effortFlags = (effort?: Effort) => (effort ? ["--effort", EFFORT[effort]] : []);
// --tools "" drops the built-in tools; --strict-mcp-config without
// --mcp-config loads no MCP servers.
const noToolsFlags = ["--tools", "", "--strict-mcp-config"];
const systemPromptFlags = (file: string) => ["--system-prompt-file", file];

// With images, stdin is one stream-json user message (text and base64 image
// blocks) instead of plain text; the model gets the bytes, no tool reads them.
async function stdinFor(prompt: string, images: string[]): Promise<string> {
  if (!images.length) return prompt;
  const content: unknown[] = prompt ? [{ type: "text", text: prompt }] : [];
  for (const f of images) {
    const { type, base64 } = await readImage(f);
    content.push({ type: "image", source: { type: "base64", media_type: type, data: base64 } });
  }
  return `${JSON.stringify({ type: "user", message: { role: "user", content } })}\n`;
}

// Short label for a tool call: the agent's own description when it gave
// one, else tool name plus path. Never the command itself.
function toolLabel(block: any, root: string): string {
  const input = block.input ?? {};
  const label =
    input.description ?? [block.name, input.file_path ?? input.pattern ?? input.skill ?? ""].join(" ");
  return String(label).replace(/\s+/g, " ").split(`${root}/`).join("").slice(0, 120);
}

// Maps one stream-json line to normalized events.
function toEvents(event: any, root: string): Event[] {
  if (event.type === "assistant") {
    const out: Event[] = [];
    for (const block of event.message?.content ?? []) {
      if (block.type === "text") out.push({ type: "text", text: block.text });
      else if (block.type === "tool_use") out.push({ type: "tool", label: toolLabel(block, root) });
    }
    return out;
  }
  if (event.type === "result") {
    if (event.is_error && !event.result) return [{ type: "error", message: event.subtype ?? "error" }];
    const usage = event.usage ?? {};
    return [
      {
        type: "result",
        result: event.result ?? "",
        costUsd: event.total_cost_usd,
        durationMs: event.duration_ms,
        inputTokens:
          (usage.input_tokens ?? 0) + (usage.cache_creation_input_tokens ?? 0) + (usage.cache_read_input_tokens ?? 0),
        outputTokens: usage.output_tokens ?? 0,
      },
    ];
  }
  return [];
}

async function* lines(stream: ReadableStream<Uint8Array>) {
  const decoder = new TextDecoder();
  let buf = "";
  for await (const chunk of stream) {
    buf += decoder.decode(chunk, { stream: true });
    let i: number;
    while ((i = buf.indexOf("\n")) >= 0) {
      yield buf.slice(0, i);
      buf = buf.slice(i + 1);
    }
  }
  if (buf) yield buf;
}

function transcriptPath(id: string): string | null {
  const projects = join(homedir(), ".claude", "projects");
  if (!existsSync(projects)) return null;
  for (const dir of readdirSync(projects)) {
    const f = join(projects, dir, `${id}.jsonl`);
    if (existsSync(f)) return f;
  }
  return null;
}

export const claude: Adapter = {
  name: "claude",

  defaultModel: "claude-opus-5-6", // 1M context without the "[1m]" suffix

  noToolsFlags,

  supportsNoTools: () => true,

  systemPromptFlags,

  images: true,

  // -p without a prompt argument reads it from stdin.
  async run({ id, prompt, model, effort, cwd, resume, noTools, systemFile, images = [], rawLog, signal, sandbox, onEvent }: RunOptions) {
    const stdin = await stdinFor(prompt, images);
    const child = track(
      Bun.spawn(
        wrapCommand(
          [
            ...cmd,
            "-p",
            "--model",
            model,
            ...effortFlags(effort),
            ...permFlags,
            ...(noTools ? noToolsFlags : []),
            ...(systemFile ? systemPromptFlags(systemFile) : []),
            ...(images.length ? ["--input-format", "stream-json"] : []),
            "--output-format",
            "stream-json",
            "--verbose",
            resume ? "--resume" : "--session-id",
            id,
          ],
          { mode: sandbox, cwd, agent: "claude", systemFile, images },
        ),
        { cwd, stdin: new Blob([stdin]), stdout: "pipe", stderr: "inherit" },
      ),
    );
    signal?.addEventListener("abort", () => child.kill("SIGINT"));
    let result = "";
    // claude's own error text, e.g. "Claude AI usage limit reached|<epoch>".
    let error: string | null = null;

    for await (const line of lines(child.stdout)) {
      appendFileSync(rawLog, `${line}\n`);
      let event: any;
      try {
        event = JSON.parse(line);
      } catch {
        continue;
      }
      if (event.type === "result" && event.is_error) error = String(event.result || event.subtype || "error");
      for (const e of toEvents(event, cwd)) {
        if (e.type === "result") result = e.result;
        await onEvent(e);
      }
    }

    const code = await child.exited;
    if (error) throw new Error(error);
    if (code !== 0) throw new Error(`claude exited with code ${code}`);
    return { result };
  },

  async lastResponse(id) {
    const f = transcriptPath(id);
    if (!f) return null;
    let last: string | null = null;
    for (const line of readFileSync(f, "utf8").split("\n")) {
      if (!line) continue;
      try {
        const entry = JSON.parse(line);
        if (entry.type !== "assistant") continue;
        for (const block of entry.message?.content ?? []) if (block.type === "text") last = block.text;
      } catch {}
    }
    return last;
  },

  // Same model as the headless run keeps the prompt cache warm. Runs in the
  // session's cwd: claude looks sessions up per project directory.
  takeOverCmd: (id, model, effort, prompt) => [...cmd, "--resume", id, "--model", model, ...effortFlags(effort), ...permFlags, ...(prompt ? ["--", prompt] : [])],

  transcriptPath,

  // Transcript assistant entries have the stream-json shape. Synthetic ones
  // (e.g. "No response requested." after an interrupt) are claude's, not the model's.
  transcriptEvents(entry, root) {
    if (entry.type !== "assistant" || entry.message?.model === "<synthetic>") return { events: [], idle: false };
    return { events: toEvents(entry, root), idle: entry.message?.stop_reason === "end_turn" };
  },
};
