import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const configScript = fileURLToPath(new URL("../study/config.sh", import.meta.url));

for (const [provider, key] of [["anthropic", "ANTHROPIC_API_KEY"], ["openai", "OPENAI_API_KEY"]]) {
  for (const mode of ["on", "dry-run"]) {
    test(`study config: ${provider}, ${mode}, env-only key`, () => {
      const dir = mkdtempSync(join(tmpdir(), "guard-study-config-"));
      try {
        const secret = "synthetic-test-secret";
        execFileSync("bash", [configScript, dir, mode, "/tmp/session-guard.so"], {
          env: { ...process.env, STUDY_PROVIDER: provider, [key]: secret },
        });
        const raw = readFileSync(join(dir, "config.json"), "utf8");
        const cfg = JSON.parse(raw);
        assert.deepEqual(Object.keys(cfg.providers), [provider]);
        assert.equal(cfg.providers[provider].keys[0].value, `env.${key}`);
        assert.equal(cfg.governance.virtual_keys[0].provider_configs[0].provider, provider);
        assert.equal(cfg.plugins[0].config.dry_run, mode === "dry-run");
        assert.ok(!raw.includes(secret));
      } finally {
        rmSync(dir, { recursive: true, force: true });
      }
    });
  }
}

test("unsupported provider and mode fail closed", () => {
  const dir = mkdtempSync(join(tmpdir(), "guard-study-config-"));
  try {
    for (const [provider, mode] of [["unknown", "on"], ["openai", "invalid"]]) {
      assert.throws(() => execFileSync("bash", [configScript, dir, mode, "/tmp/session-guard.so"], {
        env: { ...process.env, STUDY_PROVIDER: provider }, stdio: "pipe",
      }));
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
