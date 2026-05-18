# Run Current File

Adds a **Run current file** task to Zed. Open a supported file, hit your
keybind (or pick it from the task menu), output appears in the terminal
panel.

Currently supports: **Python**.

## Install

In Zed, open the command palette and run **`zed: extensions`**. Search for
**Run Current File** and click Install.

## Run a file

Two ways. Either works.

**Task picker** — no setup needed:

1. Open the file you want to run.
2. <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd> → type `task: spawn` →
   <kbd>Enter</kbd>.
3. Pick **Run current file**.

**Keybind** — faster, one-time setup:

Open <kbd>Cmd</kbd>+<kbd>K</kbd> <kbd>Cmd</kbd>+<kbd>S</kbd>
(`~/.config/zed/keymap.json`) and merge into the top-level array:

```json
{
  "context": "Editor",
  "bindings": {
    "f5": ["task::Spawn", { "task_name": "Run current file" }],
    "shift-f5": ["task::Rerun", {}]
  }
}
```

Save. Open a Python file. Press <kbd>F5</kbd> to run, <kbd>Shift</kbd>+<kbd>F5</kbd>
to re-run the last task.

## Use a different interpreter

Default is `python3` on `$PATH`. To change it (e.g. a venv, `uv run`,
`python` instead of `python3`):

1. Open Zed settings: <kbd>Cmd</kbd>+<kbd>,</kbd>.
2. Add to your `~/.config/zed/tasks.json` (overrides the extension's task
   when labels match):

   ```json
   [
     {
       "label": "Run current file",
       "command": ".venv/bin/python",
       "args": ["$ZED_FILE"],
       "cwd": "$ZED_WORKTREE_ROOT",
       "reveal": "always"
     }
   ]
   ```

## Troubleshooting

**Task doesn't appear in the picker.** Check the status bar (bottom right):
the buffer language must read **Python**. If it shows something else, the
file extension isn't recognised — confirm `.py` / `.pyi` / `.mpy`.

**`python3: command not found`.** Zed's terminal inherits your shell's
`PATH`. Run `which python3` in Zed's built-in terminal — if it's missing,
either install Python or override the command (see above).

**Module imports fail.** The task runs from the file's directory
(`$ZED_DIRNAME`). For projects that need to run from the repo root,
override `cwd` to `$ZED_WORKTREE_ROOT` in your `tasks.json`.

**Other extension caveats.** See [CONTRIBUTING.md](./CONTRIBUTING.md) for
the technical trade-offs (this extension shadows Zed's bundled Python
language config to ship its tasks).

## License

Apache-2.0.
