#!/usr/bin/env node
/**
 * Option B test vector — must match data/canonical_test_vector.json
 * Run: node scripts/verify_canonical_test_vector.mjs
 */
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const vector = JSON.parse(
  readFileSync(join(root, "data", "canonical_test_vector.json"), "utf8")
);

const sha256 = createHash("sha256")
  .update(vector.canonical_json, "utf8")
  .digest("hex");

if (sha256 !== vector.content_hash) {
  console.error("FAIL Node.js hash mismatch");
  console.error("  got:      ", sha256);
  console.error("  expected: ", vector.content_hash);
  process.exit(1);
}

console.log("PASS Node.js canonical test vector");
console.log("  content_hash:", sha256);
