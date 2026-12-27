# Code Quality Standards

- Name meaningfully. Follow word pattern generic to specific. Stop when name fully identifies what the thing is across codebase.
No: unmerged; header; login; list; data; name;
Yes: unmergedPRs, sessionCookieHeader; requestHeaders; repoOwnerLogin;
- Name = idea crystallized:
if `file_load_render_timer: Timer`, then the event it triggers should only add word to that idea: `fn onFileLoadRenderTimerTimeout`
- Make error states unrepresentable.
No: int that's never negative; ?field that can never become null;
Yes: uint for always positive values; non-null types for what can never get unset;

# Code Comments Philosophy

- Comments are only added when the code's purpose or logic is not immediately
evident.
Yes: added domain specific logic / edge cases / complex algorithms -> comment with WHY;
No: `db.connect(...) // connect to database`;
- For comments expressing doubt like `Q: <question>`, change them into relevant answer-note.

# Code reuse

- Never extract just to shorten function.
No:
```
fn onEvent(_: Event) !void {
  try handleEvent(app);
}
```
Yes: new function only if: potential for many call sites, error return type, specific an external entry point (API, CLI, event handler), a protocol/interface requirement, or direct test coverage. Otherwise inline it.
