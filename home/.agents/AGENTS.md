# Code Quality Standards

- Name meaningfully. Follow word pattern generic to specific. Stop when name fully identifies what the thing is across codebase.
No: unmerged; header; login; list; data; name;
Yes: unmergedPRs, sessionCookieHeader; requestHeaders; repoOwnerLogin;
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

- Default to inline. Flow reads top to bottom in one function.
- A new function needs one of: potential for many call sites, error return type, specific an external entry point (API, CLI, event handler), a protocol/interface requirement, or direct test coverage. Otherwise inline it.
- Never extract just to shorten a function. Length is fine; a hidden jump is not.
- Duplicating three lines once beats an abstraction guessed wrong.
