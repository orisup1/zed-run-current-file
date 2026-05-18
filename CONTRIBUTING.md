# Contributing / maintenance

## How the extension works

Zed's extension API does not let an extension add custom actions, keybinds,
or toolbar buttons. The only way to ship a "Run current file" task that's
discoverable through the existing task system is to contribute it via a
language extension — Zed loads tasks from
`languages/<Lang>/tasks.json` inside the extension directory.

But contributing a tasks file requires registering the language. Zed's
`LanguageRegistry::register_language` overwrites any existing entry with
the same name, so for each supported language this extension **shadows**
Zed's bundled config and tree-sitter queries with vendored copies.

### What survives shadowing

- LSP servers (Pyright, Ruff, etc.) — Zed registers them against the
  language name independently of the language entry.
- File matching, syntax highlighting, indentation, bracket matching —
  vendored verbatim from upstream Zed.

### What breaks under shadowing

- Toolchain pickers (Python venv selector). Extension API has no
  `toolchain_provider` slot.
- Language-specific context providers — Python's `$PYTHON_MODULE_NAME`,
  `$PYTHON_TEST_TARGET` task variables, smart pytest target inference.
  Built-in Python tasks that depend on these still appear but with less
  context, because `ContextProviderWithTasks` from `tasks.json` replaces
  the built-in one.
- Updates to upstream language config / queries — until we re-vendor.

If those regressions matter for your workflow, skip the extension and
instead put a `Run current file` entry in `~/.config/zed/tasks.json` with
a keymap binding. Same shortcut, no shadowing.

## Adding a language

```bash
scripts/vendor-language.sh bash Bash
scripts/vendor-language.sh go Go
scripts/vendor-language.sh rust Rust
```

Then:

1. Add `"languages/<Name>"` to `languages` in `extension.toml`.
2. Create `languages/<Name>/tasks.json` with a `Run current file` entry.

Reference patterns:

| Language   | command       | args                  |
|------------|---------------|-----------------------|
| Bash       | `bash`        | `["$ZED_FILE"]`       |
| Python     | `python3`     | `["$ZED_FILE"]`       |
| JavaScript | `node`        | `["$ZED_FILE"]`       |
| TypeScript | `tsx`         | `["$ZED_FILE"]`       |
| Go         | `go`          | `["run", "$ZED_FILE"]`|
| Ruby       | `ruby`        | `["$ZED_FILE"]`       |

Compile-then-run languages (Rust, C, etc.) want a shell wrapper rather than
inline `&&`. Either pre-create a `run.sh` in the user's repo, or invoke
`sh -c "..."`.

## Re-vendoring upstream

When Zed updates a language's queries upstream, re-run the vendor script
for that language and commit the diff:

```bash
scripts/vendor-language.sh python Python
git add languages/Python
git commit -m "Re-vendor Python language assets"
```

## Publishing a release

`./publish.sh [new-version]` automates the upstream PR.

Prerequisites:

- This repo pushed to GitHub with an `origin` remote.
- `gh` CLI installed and authenticated (`gh auth status`).
- Clean working tree.

What it does:

1. Bumps `version` in `extension.toml` if you pass a new version.
2. Commits, tags `v<version>`, pushes to `origin`.
3. Forks `zed-industries/extensions` (idempotent).
4. Clones the fork into a temp dir, creates a release branch off
   `upstream/main`.
5. Adds this repo as a submodule under `extensions/<id>` pinned at the
   new tag.
6. Adds or updates the `[<id>]` entry in `extensions.toml`.
7. Pushes the branch and opens a PR against `zed-industries/extensions`.

Once merged, the version appears in Zed's extension picker within a few
minutes.

### First-time prep

If the repo isn't on GitHub yet:

```bash
gh repo create zed-run-current-file --public --source=. --push
```

Then update the `repository = ` URL in `extension.toml` to match.

## License of vendored content

Vendored language config and `.scm` files come from
[zed-industries/zed](https://github.com/zed-industries/zed), Apache-2.0.
This extension is also Apache-2.0.
