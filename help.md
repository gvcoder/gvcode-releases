# gvcode — User Guide & Help

Welcome to **gvcode**, a lightweight, transparent CLI coding agent built in pure Go.

---

## 1. Installation

### Option 1: One-Line Installer (No Go Required — Linux / macOS)
Pre-built static binaries are published to the public releases repository (`gvcoder/gvcode-releases`) with SHA-256 checksum verification:
```bash
curl -fsSL https://raw.githubusercontent.com/gvcoder/gvcode-releases/main/install.sh | sh
```
*(Installs `gvcode` and `gvcode-eval` into `~/.local/bin` for Linux & macOS. Pre-built archives are available on the [Releases](https://github.com/gvcoder/gvcode-releases/releases) page.)*

### Option 2: Install with Go (For Developers with Repo Access)
If you have **Go 1.23+** installed:
```bash
GOPRIVATE=github.com/gvcoder/* go install github.com/gvcoder/gvcode/cmd/gvcode@latest
GOPRIVATE=github.com/gvcoder/* go install github.com/gvcoder/gvcode/cmd/gvcode-eval@latest
```
Make sure `$(go env GOPATH)/bin` (usually `~/go/bin`) is on your `PATH`.

### Option 3: Build & Install from Source
```bash
git clone https://github.com/gvcoder/gvcode.git
cd gvcode
make install   # builds and installs into ~/.local/bin
```

Verify it works from any folder:
```bash
gvcode --version
```

> **For maintainers (publishing a public release from the private repo)**:
> 1. Ensure the `RELEASE_TOKEN` secret (a Fine-Grained PAT with `Contents: Read and write` on `gvcoder/gvcode-releases`) is configured under *Settings → Secrets and variables → Actions*.
> 2. Push a version tag and `.github/workflows/release.yml` will test, cross-compile Linux & macOS binaries, generate `checksums.txt`, and publish to `gvcoder/gvcode-releases`:
> ```bash
> git tag v0.2.4
> git push origin v0.2.4
> ```

---

## 2. Configuration & API Key Setup

### Quickest Setup (Recommended for New Users / BETA Testers)
Run the interactive setup wizard — no manual JSON editing required:
```bash
gvcode --init
```
It lets you pick a provider (**OpenRouter**, **OpenAI**, **NVIDIA NIM Free**, **Ollama**, or **Custom**), choose a model, enter your API key with hidden input, and automatically saves `~/.config/gvcode/config.json` with `chmod 600`.

You can run `gvcode --init` again anytime to add additional providers as named profiles, then switch between them with:
```bash
gvcode                  # uses your default provider
gvcode --preset nvidia  # switches to your saved NVIDIA key & model
gvcode --preset openai  # switches to your saved OpenAI key & model
```

*(If you run `gvcode` for the first time with no config or API key set, it will automatically offer to launch this wizard.)*

---

`gvcode` works with **any OpenAI-compatible API**—including OpenAI, **NVIDIA NIM (free developer tier)**, **Ollama (local & free)**, and OpenRouter.

### Precedence Order (highest wins)
1. **CLI flags**: `--model`, `--base-url`, `--trace`, `--max-turns`
2. **Environment variables** *(recommended for API keys)*:
   - `OPENAI_API_KEY` or `GVCODE_API_KEY`
   - `OPENAI_BASE_URL` or `GVCODE_BASE_URL`
   - `GVCODE_MODEL`
   - `GVCODE_MAX_TURNS`
3. **User config file**: `~/.config/gvcode/config.json` (stored outside your git repos, recommended permissions `chmod 600`)
4. **Project config file**: `.gvcode/config.json` (for non-secret defaults like `model` or `max_turns`; `api_key` is intentionally ignored here so secrets are never committed)

---

### Option A: OpenAI
```bash
export OPENAI_API_KEY="sk-..."
gvcode --model gpt-4.1
```

### Option B: NVIDIA NIM Free Model API (`build.nvidia.com`)
NVIDIA provides free developer API credits for open-weight coding models over an OpenAI-compatible endpoint. Using the built-in `--preset nvidia` shortcut:
```bash
export NVIDIA_API_KEY="nvapi-..."
gvcode --preset nvidia
# Or pick a specific model on NVIDIA NIM:
gvcode --preset nvidia --model qwen/qwen2.5-coder-32b-instruct
```

### Option C: OpenRouter (Multi-Model Gateway)
```bash
export OPENROUTER_API_KEY="sk-or-v1-..."
gvcode --preset openrouter
# Or choose any tool-calling model on OpenRouter:
gvcode --preset openrouter --model google/gemini-2.5-flash
```

### Option D: Local & Free with Ollama
No API key needed:
```bash
ollama pull qwen2.5-coder:14b
gvcode --preset ollama
```

List all built-in presets anytime:
```bash
gvcode --list-presets
```

### Option E: Persistent User Config File (`~/.config/gvcode/config.json`)
`gvcode` does not auto-create this file — it is optional. Create it once if you prefer not to export env vars in every terminal (using `"preset"` automatically sets `base_url` and default `model`):
```bash
mkdir -p ~/.config/gvcode
cat << 'EOF' > ~/.config/gvcode/config.json
{
  "preset": "openrouter",
  "api_key": "sk-or-v1-your-key-here",
  "model": "anthropic/claude-sonnet-4",
  "max_turns": 25
}
EOF
chmod 600 ~/.config/gvcode/config.json
```
*(You can also set `"preset": "openai"`, `"nvidia"`, or `"ollama"`, or specify a custom `"base_url"` directly. `gvcode` warns on startup if `config.json` is looser than `chmod 600`.)*

---

## 3. Working with `gvcode`

### Interactive Mode (REPL)
Run `gvcode` inside any project directory:
```bash
cd /path/to/your/project
gvcode
```
Ask it to explore, explain, edit, or test code:
```text
gvcode> Explain the architecture of this repository.
gvcode> Add a unit test for the parser and run go test.
```

### Single-Shot Mode (`-p` / `--print`)
Run a single prompt and exit (great for scripts or quick questions):
```bash
gvcode -p "Summarize what main.go does"
```

### CLI Flags
| Flag | Description |
| :--- | :--- |
| `--init` | Run the interactive setup wizard to add/update provider profiles & API keys |
| `--plain` | Use the classic plain streaming REPL instead of the full-screen Bubble Tea TUI |
| `--preset <name>` | Use a named provider preset or saved profile (`openai`, `nvidia`, `ollama`, `openrouter`) |
| `--list-presets` | List built-in provider presets and exit |
| `--model <name>` | Override the active model |
| `--base-url <url>` | Override the OpenAI-compatible API base URL |
| `--trace <file>` | Write structured JSONL harness trace events to `<file>` |
| `--max-turns <n>` | Max tool-calling iterations per user prompt (default: `25`) |
| `-p`, `--print <prompt>` | Run a single prompt non-interactively and exit |
| `--yes` | Auto-approve all tool calls without prompting *(use with caution)* |
| `--resume <id\|last>` | Resume a saved session by ID, prefix, or `last` |
| `--sessions` | List saved sessions and exit |
| `--no-save` | Disable automatic session persistence |
| `--no-token-opt` | Disable stale tool-output pruning (for A/B testing) |
| `--compact-tokens <n>` | Auto-compact context above `<n>` est. tokens (default `60000`, `-1` to disable) |
| `--version` | Print the `gvcode` version and exit |

### Built-In Slash Commands
| Command | What it does |
| :--- | :--- |
| `/help` | Show available commands |
| `/init` | Explore the current repository and generate a concise `GVCODE.md` |
| `/clear` | Clear conversation history (starts a new session ID) |
| `/compact` | Summarize older turns to reduce context token usage |
| `/sessions` | List recent saved sessions |
| `/resume <id\|last>` | Load and resume a saved session mid-REPL |
| `/model [name]` | Show or switch the active model mid-session |
| `/cost` | Show session LLM call count and token usage (including cache reads) |
| `/trace [on\|off\|path]` | Turn JSONL harness tracing on/off at runtime |
| `/tools` | List all registered tools and their risk levels |
| `/exit` | Quit `gvcode` (or press `Ctrl+D`) |

### Interrupting (`Ctrl+C`)
- Pressing `Ctrl+C` while the model is streaming or a command is running **cancels just that turn** and returns you cleanly to the `gvcode>` prompt without losing your conversation.

---

## 4. Permissions & Safety

`gvcode` protects your machine using a two-tier permission gate:
- **Auto-approved (Read-only inside workspace)**: `read_file`, `glob`, `grep`
- **Requires approval (Mutating or outside workspace)**: `edit_file`, `write_file`, `bash`

Before any mutating action runs, you'll see a **colored unified diff** (or the exact shell command) and a prompt:
- `y` — Allow this one time
- `a` — Allow for the rest of this session (for `bash`, scoped to the command's base binary—e.g. approving `go test` allows `go build`, not `rm`)
- `n` — Deny (you can optionally type a short reason that gets sent back to the model so it can adjust its approach)

### Project Instructions (`GVCODE.md`)
Run `/init` inside any repository to have `gvcode` inspect the codebase and generate a `GVCODE.md` automatically (or drop your own `GVCODE.md`, `CLAUDE.md`, or `AGENTS.md` in the repo root). `gvcode` automatically includes it in the system prompt on every session.

---

## 5. Inspecting How the Harness Works (`--trace`)

To see every step of the agent loop under the hood, start with `--trace`:
```bash
gvcode --trace ./trace.jsonl
```
Or toggle it live inside a session with `/trace on ./trace.jsonl`.

Each line in `trace.jsonl` is a timestamped JSON event (`llm_request`, `llm_response`, `tool_exec`). Inspect it with `cat` or `jq`:
```bash
cat trace.jsonl | jq .
```

---

## 6. Running Evals (`gvcode-eval`)

`gvcode` includes a built-in evaluation runner (`cmd/gvcode-eval`) with 5 self-contained coding tasks and objective graders, so you can benchmark models or measure harness optimizations (like token pruning) scientifically.

### Build & List Eval Tasks
```bash
go build -o gvcode-eval ./cmd/gvcode-eval
./gvcode-eval --list
```

### Capture a Baseline Scorecard
```bash
# Run all 5 tasks with OpenAI and save a baseline report
export OPENAI_API_KEY="sk-..."
./gvcode-eval --out eval-results/baseline.json --trace-dir eval-results/traces

# Or run on NVIDIA NIM free tier
export NVIDIA_API_KEY="nvapi-..."
./gvcode-eval --preset nvidia --out eval-results/nvidia.json

# Or run a single task quickly
./gvcode-eval --preset ollama --task 02-bugfix-go
```

### A/B Compare Two Runs
```bash
./gvcode-eval --compare eval-results/baseline.json --out eval-results/after-opt.json
```
This prints pass-rate, input/output token, LLM call count, and latency deltas side by side.
