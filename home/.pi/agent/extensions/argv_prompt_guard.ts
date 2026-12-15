import { spawnSync } from "node:child_process";
import { parseArgs, type ExtensionAPI } from "@earendil-works/pi-coding-agent";

const HELP_BYPASS = "PI_NO_CLI_PROMPTS_HELP";

export default function (pi: ExtensionAPI) {
	if (process.env[HELP_BYPASS] === "1") return;

	const args = parseArgs(process.argv.slice(2));
	const prompt = args.messages.length > 0 || args.fileArgs.length > 0 || args.print;
	if (!args.help && !args.version && !args.export && args.listModels === undefined && args.mode !== "rpc" && prompt) {
		showHelp();
	}

	pi.on("input", (_event, ctx) => {
		if (ctx.mode === "tui") return;
		showHelp();
		return { action: "handled" };
	});
}
function showHelp(): never {
	const entry = process.argv[1];
	const script = entry && /\.(?:c|m)?js$|\.ts$/.test(entry) ? [entry] : [];
	const result = spawnSync(process.execPath, [...script, "--help"], {
		env: { ...process.env, [HELP_BYPASS]: "1" },
		stdio: "inherit",
	});
	process.exit(result.status ?? 1);
}
