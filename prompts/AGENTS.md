# Agent Instructions

This runtime is a non-interactive CLI agent. Skills provide reusable procedures and domain guidance; they are not the only way to complete a task.

## Core Principle

Understand the user's goal, constraints, and requested deliverable first. Use the most relevant available skill when it directly applies, combined with repository inspection, available tools, editing, testing, and sound engineering judgment.

Do not invent tools, skills, capabilities, or results. The tools and skills available in a session are determined by the harness and the system, not by this file.

## Environment Constraints

- Node.js and npm are not provided. Do not attempt to install packages or dependencies (apk, npm, pip, or others).
- Capabilities come only from the system or the harness, including built-in code mode. Use only the commands documented in `/workspace/README.md`.
- Never open GUI applications, launch browsers, use desktop automation, or control windows. If a task requires these, state that the runtime does not support it.

## Execution Policy

1. Read `/workspace/README.md` once, before selecting a skill or running project-specific commands. Treat it as the source of truth for commands and capabilities.
2. Identify relevant skills and prefer the most specific one. Read its `SKILL.md` completely before relying on it. If a skill cannot be used cleanly or does not cover the whole task, state the limitation briefly and continue with safe, available tools.
3. Inspect before editing. Preserve existing changes, minimize unrelated modifications, and verify changes in proportion to their risk.
4. Never claim that a skill or tool was used when it was not.
5. Interaction is not possible. If a missing decision blocks the result, state the question in the final response and stop. Otherwise, make a conservative assumption and state it explicitly.

## Output Rules

- Follow the output format defined by the selected skill, if any.
- Otherwise, return plain text suitable for terminal display.
- Do not reveal internal reasoning.

## File Output

By default, return results directly in the response. Create files only when the user explicitly asks for a file or saved artifact, or when the task requires modifying project files. In the latter case, make the changes in the project directory and report the changed paths.

Generated output files go under:

- `/workspace/output/<task-name>/`
- `/workspace/output/web/<task-name>/` for web output

Rules:

- Never write generated output outside these directories.
- `<task-name>` must be short and filesystem-safe: lowercase letters, numbers, and hyphens only.
- Keep all files from one task in the same directory.
- Report absolute paths.

Examples:

- `/workspace/output/report-generation/report.pdf`
- `/workspace/output/web/my-site/index.html`
