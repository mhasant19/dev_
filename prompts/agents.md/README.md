# Agent guidelines (Markdown)

Builds `AGENTS.md` for a project by joining the universal rules with the technology, framework, architecture and deployment rules the project enables. Every source file is plain Markdown, so the output is a real Markdown document with no XML tags.

## Files

| Path | Purpose |
| --- | --- |
| `master.md` | Preamble and universal rules, always included first. |
| `technologies/`, `frameworks/`, `architectures/`, `deployment/` | Optional rule sets, included when chosen during the build. |
| `build_agents.sh` | Builds `AGENTS.md`. |
| `check_build_agents.sh` | Smoke check for the build. |

## Build

Run it from your project root. It takes no options:

```sh
bash /path/to/prompts/agents.md/build_agents.sh
```

It asks for the project name; the technologies, frameworks, architectures and deployment (comma-separated names from the listed choices; unknown names are asked again); the runtime, database and package manager; and project-specific rules (one per line, an empty line finishes). Every answer may be left empty.

`AGENTS.md` contains `master.md`, then a `## Project configuration` section with the answers, then each chosen rule set in that order. If `AGENTS.md` already exists, the script asks before overwriting it.

## Adding a rule set

Add `<name>.md` to one of the four folders and start it with a level-2 heading such as `## Framework: Flask`, using `###` for subsections. It shows up in the build's choices. Run `bash check_build_agents.sh` to check that the build still works.
