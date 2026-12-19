# gvcode — Public Releases

Pre-built static binaries and installer for **gvcode**, a lightweight CLI coding agent built in Go (Linux & macOS).

## Install (Linux / macOS — No Go Required)

```bash
curl -fsSL https://raw.githubusercontent.com/gvcoder/gvcode-releases/main/install.sh | sh
```

Installs `gvcode` and `gvcode-eval` into `~/.local/bin` with SHA-256 checksum verification.

## Quick Start

Run the interactive setup wizard to configure your provider (OpenRouter, OpenAI, NVIDIA NIM free tier, or local Ollama):

```bash
gvcode --init
gvcode
```

See [help.md](help.md) for full documentation, slash commands, permissions, and evals.
