# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a seminar/workshop repository for **Thinking Code Education**. It contains materials for a live demonstration of AI-assisted development, structured around building a healthcare patient records application ("PatientHub").

This is **not a code repository** — it holds prompt files, presentation materials, and empty demo directories. There is no build system, test suite, or runnable application here.

## Repository Structure

- `Prompt#1` — Detailed, well-structured prompt (source of truth for Act 1)
- `prompt#2-confusion` — Intentionally vague prompt (source of truth for Act 2)
- `Prompt#3-Guardrails` — Comprehensive guardrails document (source of truth for Act 3+4 CLAUDE.md)
- `Demo-Act1/` — Git-initialized working directory for Act 1, contains `prompt.txt`
- `Demo-Act2/` — Git-initialized working directory for Act 2, contains `prompt.txt`
- `Demo-Act3+4/` — Git-initialized working directory for Acts 3 & 4, contains `CLAUDE.md`, `prompt-act3.txt`, `prompt-act4.txt`
- `demo-commands` — Quick-reference Docker commands for use during the live demo
- `pre-pull.sh` — Script to pre-download all Docker base images (~2GB) the night before
- `setup-env.sh` — Pre-flight checklist script (Docker, images, git, ports, Claude Code, env vars)
- `seminar-script-enterprise-java-v3.docx` — Full presentation script
- `seminar-docker-cheatsheet.pdf` — Docker reference cheatsheet
- `The Creator Mindset - Founder Voice.md` — Thinking Code Education philosophy document

## Seminar Flow

1. **Act 1 — The Speed Demo** (10 min): `cd Demo-Act1`, paste `prompt.txt` into Claude Code, then `docker compose up --build`. Shows a polished full-stack app built from a detailed prompt.
2. **Act 2 — The Confusion Amplifier** (15 min): `docker compose down` in Act 1, `cd Demo-Act2`, paste `prompt.txt`. Shows that a vague prompt produces a beautiful but non-compliant app. Inspect with commands from `demo-commands`.
3. **Act 3 — Fundamentals + AI** (20 min): `docker compose down` in Act 2, `cd Demo-Act3+4`. Show the pre-existing `CLAUDE.md`, then paste `prompt-act3.txt`. Builds the compliant version.
4. **Act 4 — Agent Teams** (15 min): Still in `Demo-Act3+4`, set `export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`, paste `prompt-act4.txt`. Adds clinical notes, emergency access, and QA tests in parallel.

## Pre-Seminar Setup

```bash
./pre-pull.sh                  # Night before: download Docker images
export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1  # For Act 4
./setup-env.sh                 # Morning of: verify everything is ready
```

## Tech Stack (for generated code, not this repo)

The prompts target:
- **Backend**: Java 21, Spring Boot 3.2, Maven, Spring Security, Kafka, Flyway, PostgreSQL 16
- **Frontend**: React 18, Vite, TailwindCSS
- **Infrastructure**: Docker Compose with postgres, kafka (KRaft), kafdrop, backend, frontend containers
- **Entry point**: `docker compose up --build`
