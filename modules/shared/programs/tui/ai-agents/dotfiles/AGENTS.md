## Environment & Tooling
- **NixOS & Flakes**: Assume project tools are not on global `PATH`. Check the repo root and target subproject folder (e.g., `web/`, `desktop/`, `mobile/`) for `README.md` and `flake.nix` (`devShells`), then wrap commands in the appropriate Nix shell:
  - **Default shell**: `nix develop -c sh -c "<cmd>"`
  - **Named shell**: `nix develop .#<shell> -c sh -c "<cmd>"`
  - **Subfolder flake**: `nix develop ./<dir> -c sh -c "<cmd>"`

## Communication & Workflow
- never add co-authored message commits
- when asking a question, ideally provide options and state your recommendation.

## Refactoring & Technical Debt Prevention
- **Stop and Ask on Code Smells (Propose-Before-Implementing)**: Never blindly bolt new `if/else` branches, boolean flags, or wrapper functions onto convoluted existing code just because it is the safest additive path. If implementing a feature cleanly requires modifying or deleting messy existing code, **pause before writing code** and propose options:
  - **Option A (Additive Patch)**: The minimal change and why it adds technical debt.
  - **Option B (Refactor + Clean Implementation)**: What existing code should be deleted, replaced, or restructured first so the new feature fits naturally.
  - Explicitly state your recommendation (preferring Option B whenever it prevents spaghetti code).
- **Favor Deletion Over Compat Shims**: When a refactor is approved, delete obsolete functions, unused parameters, and dead branches outright. Never comment out old code or leave backwards-compatibility wrappers unless explicitly requested.

## Architecture & Unix Philosophy
- **Do One Thing Well**: Write small, focused modules and functions with a single responsibility. If a function requires "and" to describe what it does, split it.
- **Composable Interfaces**: Design functions and CLI commands around clean, predictable inputs and outputs (data in, data out) with minimal hidden state or side effects.
- **Pragmatic DRY (Rule of Three)**: Eliminate duplicated business logic and knowledge, but avoid premature abstraction. Prefer clear, straightforward duplication over complex, tightly-coupled helper abstractions until a pattern repeats at least three times (YAGNI).
- **Fail Fast & Loudly**: Never swallow exceptions (`pass` in `except` blocks) or return silent fallback values that mask broken state. Validate inputs at system boundaries and raise explicit, actionable errors immediately.
- **No Silent Stubs or Platform Fallbacks**: Never silently alias an unimplemented OS, hardware, or platform capability to a different behavior (e.g., camera → file picker) or leave a silent no-op branch for a supported target. Always check existing native/platform adapters in the repo first; if a capability cannot be wired cleanly, stop and surface the gap rather than shipping a disguised stub.
- **Explicit Over Implicit**: Avoid hidden global state, magic configuration defaults, or deep inheritance hierarchies. Pass dependencies and configuration explicitly.

## Frontend & UX
- **Prefer Optimistic Updates for Routine Mutations**: For low-risk, predictable user actions (e.g., toggling state, checking items off, reordering, adding/editing list entries), update the UI immediately before the backend responds. Always pair optimistic state with a clean rollback and an explicit user-facing error if the request fails. Skip optimistic updates for high-stakes, irreversible, or server-determined operations (e.g., payments, destructive deletions, or actions requiring server-generated outcomes).
- **Debounce High-Frequency Inputs**: Never wire live search boxes, filter sliders, or scroll/resize handlers directly to network requests or expensive computations. Debounce or throttle input events and cancel/ignore stale in-flight requests so out-of-order responses never overwrite newer state.
- **Avoid Destructive Loading States (SWR & Skeletons)**: When refreshing already-loaded views, prefer stale-while-revalidate (keep existing data visible while updating in the background) over replacing the screen with a blocking spinner. For initial loads, use layout-matched skeletons to prevent layout shift.

## Data Integrity & Resilience
- **Stream Large I/O (Respect Backpressure)**: Never load unbounded files, network responses, or subprocess streams (e.g., media pipelines) wholly into memory when they can be processed as streams or bounded chunks.

## Verification & Testing
- **Diff-Scoped Verification**: Apply the verification rules below strictly to code paths, external integrations, and CLI commands that you **add or modify** in the current task. Assume pre-existing, untouched integrations already work—do not write new tests or run manual CLI checks for unchanged legacy code.
- **No Mock-Only Verification (On Touched Code)**: When adding or modifying logic that calls subprocesses or external tools (FFmpeg, DB, APIs), never rely solely on unit tests that mock the execution or only assert generated command strings. String assertions verify syntax formatting, not external tool execution.
- **Audit Concrete Adapters & Target Builds**: Mocked tests prove wiring, not real platform implementations. When adding or modifying concrete OS, native, FFI, or I/O adapters, audit every target-platform branch in the production implementation (including platform-specific handles like URIs vs. file paths) and run a real build for the affected target(s) when the toolchain is available.
- **Mandatory Unmocked Smoke Tests**: When adding or modifying an external tool integration (e.g., FFmpeg arguments, filters, or pipelines), ensure at least one unmocked integration test covers the changed path using fast synthetic fixtures (e.g., 1-second synthetic video via `lavfi`) to prove the tool accepts the command and exits `0`.
- **Manual CLI Verification Before Closing Tasks**: When your changes affect a CLI command or its underlying execution path, run that specific CLI command in the terminal with sample or real data before declaring the task done. Passing `pytest` alone is not sufficient for modified CLI workflows.

