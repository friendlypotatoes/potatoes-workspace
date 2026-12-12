// Parser tests for the OKF compiler. Run: npm test
import test from "node:test";
import assert from "node:assert/strict";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { compileTemplates, computationOf, humanVerifier, splitConcept } from "./okf.mjs";

const BUNDLE = join(dirname(fileURLToPath(import.meta.url)), "..", "knowledge");

test("the real bundle compiles to 4 templates with stable ids", () => {
  const rows = compileTemplates(BUNDLE);
  assert.equal(rows.length, 4);
  assert.deepEqual(rows.map((r) => r.id), ["tpl.done_gate", "tpl.evening_loop", "tpl.morning_loop", "tpl.release"]);
  for (const r of rows) assert.match(r.concept_sha256, /^[0-9a-f]{64}$/);
});

test("a concept without frontmatter is refused", () => {
  assert.throws(() => splitConcept("x.md", "# no frontmatter\n"), /no frontmatter/);
});

test("computationOf skips shell comments inside a fenced block", () => {
  const body = "# Computation\n\n```sh\n# not a heading\nnpm run check\n```\n";
  assert.equal(computationOf("x.md", body), "# not a heading\nnpm run check");
});

test("an agent never verifies; only a dated human entry does", () => {
  assert.equal(humanVerifier([{ by: "agent:bot", at: "2026-01-01" }]), false);
  assert.equal(humanVerifier([{ by: "human:potatoes", at: "2026-01-01" }]), true);
  assert.equal(humanVerifier(undefined), false);
});
