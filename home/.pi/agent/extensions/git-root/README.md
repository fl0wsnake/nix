# @nicknisi/pi-git-root

Automatically starts Pi sessions at the Git repository root when Pi is launched from a subdirectory.

Pi binds its tools and session context to the working directory at startup. The extension finds the Git root and switches
the session there, so file tools, shell commands, and permission checks use the whole repository.

## Install

```bash
pi install npm:@nicknisi/pi-git-root
```

For local development:

```bash
pi install /path/to/pi-extensions/packages/git-root
```

## Behavior

- On session start, checks `git rev-parse --show-toplevel` from the current directory.
- If Pi started below the repository root, it switches to a session whose working directory is that root.
- Existing saved sessions are forked with their transcript preserved. The original session remains available, and Pi
  switches to the new root session.
- A fresh persisted session is recreated at the root with its in-memory setup entries preserved.
- Outside a Git repository, the extension does nothing.
- `/git-root-cwd` runs the same switch manually.

Pi does not expose a live working-directory setter. The extension changes the process directory and uses Pi's session
switch API to rebuild the session runtime with the root as its working directory.

`--no-session` disables automatic switching because Pi has no persisted session to switch.

## Dependencies

- Peer: `@earendil-works/pi-coding-agent` — `ExtensionAPI`, `ExtensionCommandContext`, `SessionManager`,
  `pi.registerCommand`, `pi.sendUserMessage`, and the session lifecycle events.
