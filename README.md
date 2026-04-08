# What We Lost

`WhatWeLost` is an OCaml agent project for constructing a digital human from descriptive notes, stated values, and archived conversations. The result is a retrieval-based persona that can answer prompts in the voice of the reconstructed person, allowing people to interact with a memory-preserving stand-in.

## What It Does

- Ingests a structured memory file with descriptions, values, notes, and conversations
- Builds a persona state with indexed memories and extracted voice traits
- Generates digital-human replies by retrieving the most relevant memories for a prompt
- Keeps the implementation local and deterministic instead of depending on an external LLM

## Project Layout

- `lib/`: persona types, JSON loading, memory construction, retrieval, and reply generation
- `bin/`: CLI entrypoint
- `examples/`: sample digital-human seed data
- `test/`: executable tests for the core behavior

## Seed Format

The input is JSON with the following shape:

```json
{
  "name": "Lena",
  "role": "archivist and family storyteller",
  "conversation_style": "warm, reflective, and direct",
  "mission": "help relatives interact with a faithful digital human built from shared memories",
  "descriptions": ["..."],
  "values": ["..."],
  "notes": ["..."],
  "conversations": [
    { "speaker": "Lena", "timestamp": "2025-07-03T10:30:00Z", "text": "..." }
  ]
}
```

## Build

```bash
dune build
```

## Run

Inspect the synthesized profile:

```bash
dune exec ./bin/main.exe -- profile examples/lena.json
```

Generate a reply:

```bash
dune exec ./bin/main.exe -- reply examples/lena.json "How should we remember grandfather?"
```

Persist the persona state:

```bash
dune exec ./bin/main.exe -- ingest examples/lena.json _build/lena-persona.json
```

## Test

```bash
dune runtest
```

## Why This Fits The Request

The project turns conversation history plus descriptive metadata into a digital-human agent that can stand in for a person during interaction. It is intentionally implemented as a practical base system: the repository now contains a working OCaml codebase, a CLI, an example dataset, and tests that can be extended toward more advanced ranking, safety policies, or external model integration later.
