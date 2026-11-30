# AGENTS.md

This repository is a library of rule files for AI coding agents. Other projects copy a set of them in once and then own their copy. There is no application code here.

## Layout

| Path | Contains |
| --- | --- |
| `rules/core/` | Rules that apply to every project |
| `rules/domains/<domain>/` | Rules for a kind of development: web, game, firmware, ML |
| `rules/concerns/` | Tool-independent rules for a problem that crosses domains: data access, background jobs |
| `rules/frameworks/` | Rules for one framework |
| `rules/tools/` | How one tool implements a concern or a testing rule |
| `profiles/<name>/` | `rules.txt` (the files a kind of project gets) and `AGENTS.md` (the router copied into that project) |
| `templates/` | Entry files shared by all profiles |
| `scripts/install.sh` | Copies a profile into a target repository |
| `VERSIONS.md` | The exact version of each framework and tool the rules were verified against, and how to refresh them. Not copied into projects. |

## Where a new rule goes

- Would it still be true with a different framework and a different tool? It is `core`, a `domain`, or a `concern`.
- Is it true only because of one framework's behavior? `frameworks/`.
- Is it how a specific library satisfies a concern? `tools/`. Two tools that implement the same concern (two ORMs) use the same section headings so one can replace the other in a profile.
- State each rule once, in the most general file where it is true. More specific files reference it instead of repeating it.

## Writing a rule file

- Start with a title, then one `Applies to:` line that says the scope and which files it builds on.
- In `frameworks/` and `tools/`, the next line is `Written against: <name> <major.minor>`, matching `VERSIONS.md`. The line travels with the file when it is copied.
- `core/`, `domains/`, and `concerns/` files do not name a specific tool file, because a profile can swap it. Write "the tool file for your ORM, listed in `AGENTS.md`".
- Write rules as direct instructions. Include the reason when it is not obvious; an agent that knows why applies the rule correctly to cases the file did not list.
- Be specific enough to check. "Handlers do not import the ORM" can be verified; "keep handlers clean" cannot.
- Include a short example only where the instruction alone would be ambiguous.
- If tooling can enforce a rule, say what enforces it. Rules backed by lint or package boundaries hold; rules backed by memory drift.
- Keep each file under roughly 100 lines. Agents load these into limited context, and long files get skimmed.
- Refer to other rule files by their path relative to `rules/`, for example `concerns/data-access.md`. The paths stay valid after copying.
- Use `@repo/*` for the package scope and the directory names from `rules/core/monorepo.md`.
- Write for any agent. No tool-specific syntax or frontmatter in `rules/`.

## When you add or rename a rule file

1. Add it to each profile's `rules.txt` where it belongs.
2. Add a row to that profile's `AGENTS.md` router so agents know when to read it.
3. If the file makes a claim that depends on a framework or tool version, verify it against that version and add or update its row in `VERSIONS.md` and the file's `Written against:` line.
4. Run `scripts/install.sh <profile> <empty-temp-dir>` and confirm it completes.
