import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import {
  SessionManager,
  type ExtensionAPI,
  type ExtensionCommandContext,
} from '@earendil-works/pi-coding-agent';

const COMMAND_NAME = 'git-root-cwd';
const GIT_TIMEOUT_MS = 5_000;

function repoRootForCwd(cwd: string): string | null {
  try {
    const result = spawnSync('git', ['-C', cwd, 'rev-parse', '--show-toplevel'], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
      timeout: GIT_TIMEOUT_MS,
    });
    if (result.error || result.status !== 0 || typeof result.stdout !== 'string') return null;
    const repoRoot = result.stdout.trim();
    return repoRoot ? resolve(repoRoot) : null;
  } catch {
    return null;
  }
}

function sessionDirForRoot(ctx: ExtensionCommandContext): string | undefined {
  const currentSessionDir = ctx.sessionManager.getSessionDir();
  const defaultSessionDir = SessionManager.create(ctx.cwd).getSessionDir();
  return currentSessionDir === defaultSessionDir ? undefined : currentSessionDir;
}

function rootSessionFile(ctx: ExtensionCommandContext, repoRoot: string): string {
  const sourceSessionFile = ctx.sessionManager.getSessionFile();
  if (!sourceSessionFile) {
    throw new Error('Pi session persistence is disabled, so the session cannot switch working directories.');
  }

  const sessionDir = sessionDirForRoot(ctx);
  if (existsSync(sourceSessionFile)) {
    const forkedSession = SessionManager.forkFrom(sourceSessionFile, repoRoot, sessionDir);
    const forkedSessionFile = forkedSession.getSessionFile();
    if (!forkedSessionFile) throw new Error('Pi did not create a session file at the Git root.');
    return forkedSessionFile;
  }

  const newSession = SessionManager.create(repoRoot, sessionDir);
  const newSessionFile = newSession.getSessionFile();
  const newSessionHeader = newSession.getHeader();
  if (!newSessionFile || !newSessionHeader) throw new Error('Pi did not prepare a session at the Git root.');

  mkdirSync(dirname(newSessionFile), { recursive: true, mode: 0o700 });
  const sessionEntries = ctx.sessionManager.getEntries();
  const rootSessionLines = [newSessionHeader, ...sessionEntries].map((entry) => JSON.stringify(entry));
  writeFileSync(newSessionFile, `${rootSessionLines.join('\n')}\n`, {
    encoding: 'utf8',
    flag: 'wx',
    mode: 0o600,
  });
  return newSessionFile;
}

export default function gitRootExtension(pi: ExtensionAPI): void {
  let pendingStartupSwitch: ReturnType<typeof setTimeout> | undefined;

  pi.registerCommand(COMMAND_NAME, {
    description: 'Switch this Pi session to the Git repository root',
    handler: async (_args, ctx) => {
      const repoRoot = repoRootForCwd(ctx.cwd);
      if (!repoRoot) {
        ctx.ui.notify('The current directory is not inside a Git repository.', 'warning');
        return;
      }

      if (repoRoot === resolve(ctx.cwd)) return;

      const previousProcessCwd = process.cwd();
      try {
        const targetSessionFile = rootSessionFile(ctx, repoRoot);
        process.chdir(repoRoot);
        const result = await ctx.switchSession(targetSessionFile, {
          withSession: async (replacementCtx) => {
            if (replacementCtx.hasUI) {
              replacementCtx.ui.notify(`Pi session moved to ${repoRoot}`, 'info');
            }
          },
        });
        if (result.cancelled) {
          process.chdir(previousProcessCwd);
          if (ctx.hasUI) ctx.ui.notify('The Git root switch was cancelled.', 'warning');
        }
      } catch (error) {
        try {
          process.chdir(previousProcessCwd);
        } catch {
          // Preserve the session-switch error if the original directory disappeared.
        }
        const message = error instanceof Error ? error.message : String(error);
        try {
          ctx.ui.notify(`Could not switch to Git root: ${message}`, 'error');
        } catch {
          process.stderr.write(`git-root-cwd: ${message}\n`);
        }
      }
    },
  });

  pi.on('session_start', (_event, ctx) => {
    const repoRoot = repoRootForCwd(ctx.cwd);
    if (!repoRoot || repoRoot === resolve(ctx.cwd)) return;
    if (!ctx.sessionManager.getSessionFile()) return;

    if (pendingStartupSwitch) clearTimeout(pendingStartupSwitch);
    pendingStartupSwitch = setTimeout(() => {
      pendingStartupSwitch = undefined;
      pi.sendUserMessage(`/${COMMAND_NAME}`, { expandPromptTemplates: true });
    }, 0);
  });

  pi.on('session_shutdown', () => {
    if (pendingStartupSwitch) clearTimeout(pendingStartupSwitch);
    pendingStartupSwitch = undefined;
  });
}
