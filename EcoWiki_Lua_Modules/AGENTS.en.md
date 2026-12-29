# AI Rules & Context: Wiki Project (Lua & JSON) — English Version

## 📌 Project Overview
This is a Wiki project where content and logic are separated:
- **Logic and templates**: Written in **Lua** (modules for markup generation, parsing and data processing).
- **Data**: Stored as **JSON** (databases, reference tables, static structures).

## 📂 Repository Structure
* `/Data/` — Reference tables, translations, configurations and static data in JSON.

## 🛠 Tech Stack & Requirements

### 1. Lua Guidelines
- **Version**: Lua 5.1.5 / Luajit (the standard for MediaWiki Scribunto). Do not use features from Lua 5.2+.
- **Code style**:
  - Use only local variables by default (`local foo = ...`).
  - **Security**: Do not use functions forbidden in the Wiki (`os`, `io`, `debug`, `require` for external system libraries) unless running in a local CLI environment.

### 2. JSON Guidelines
- **Validity**: Strict JSON only. No trailing commas (commas at the end of lists/objects), single quotes or comments.
- **Links**: If JSON references a Lua module (or vice versa), verify that keys/names match exactly.

## 🤖 AI Core Instructions (Rules)
1. **Do not modify JSON**
2. **When modifying Lua**:
	- When reading JSON files always use `mw.ext.data.get` to get data from the shared MediaWiki database, but the reference must be moved into a separate Lua file to enable caching via `mw.loadData`.
	- Always validate incoming data from JSON files with the `assert` function.