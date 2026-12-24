// Run: node --test tests/agents-plus-branches.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { branchEntries } from "../home/dot_config/herdr-app/mods/agents-plus/branches.js";

const parse = (label, cwd = "/work/app") => branchEntries(label, cwd, "/home/me");

test("an entry without a folder uses the terminal's own", () => {
  assert.deepEqual(parse("feat/a, feat/b,,feat/a"), [{ cwd: "/work/app", branch: "feat/a" }, { cwd: "/work/app", branch: "feat/b" }]);
  assert.deepEqual(parse("::feat/a"), [{ cwd: "/work/app", branch: "feat/a" }]);
  assert.deepEqual(parse("feat/a", null), []);
});

test("an entry can name its folder, with ~ expanded", () => {
  assert.deepEqual(parse("~/code/x::feat/a"), [{ cwd: "/home/me/code/x", branch: "feat/a" }]);
  assert.deepEqual(parse("/srv/my repo :: feat/a", null), [{ cwd: "/srv/my repo", branch: "feat/a" }]);
  assert.deepEqual(parse("~/code/x::"), []);
});

test("the same branch in two folders is two entries, repeated in one folder is one", () => {
  assert.deepEqual(parse("feat/a,~/x::feat/a,/home/me/x::feat/a").map((e) => e.cwd), ["/work/app", "/home/me/x"]);
});
