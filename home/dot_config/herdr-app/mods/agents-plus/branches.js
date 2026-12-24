// A `work.branch` label: comma-separated `[<repo folder>::]<branch>` entries, as { cwd, branch }.
// Without a folder, an entry belongs to the terminal's own (`cwd`). One entry per folder and
// branch: the same branch name in two repos is two pieces of work.
export function branchEntries(label, cwd, home) {
  const entries = new Map();
  for (const entry of label.split(",")) {
    const sep = entry.lastIndexOf("::");
    const folder = sep < 0 ? "" : entry.slice(0, sep).trim().replace(/^~(?=\/|$)/, home);
    const branch = (sep < 0 ? entry : entry.slice(sep + 2)).trim();
    const e = { cwd: folder || cwd, branch };
    if (e.cwd && e.branch) entries.set(`${e.cwd}\u0000${e.branch}`, e);
  }
  return [...entries.values()];
}
