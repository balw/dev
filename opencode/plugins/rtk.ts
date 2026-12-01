import { execFile } from "node:child_process"

// OpenCode V2 port of the RTK hook. `rtk init --opencode` writes a V1 plugin, which does not run in V2,
// so balw deploys this one instead. `rtk rewrite` prints the rewritten command (exit 1 means no rewrite).
const rewrite = (command: string) =>
  new Promise<string>((resolve) => {
    execFile("rtk", ["rewrite", command], (_error, stdout) => resolve(String(stdout ?? "").trim()))
  })

export default {
  id: "rtk",
  async setup(ctx: any) {
    await ctx.shell.hook("create.before", async (event: { command: string }) => {
      if (!event.command) return
      const rewritten = await rewrite(event.command)
      if (rewritten && rewritten !== event.command) event.command = rewritten
    })
  },
}
