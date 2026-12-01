#!/usr/bin/env node
// Sinh client API TypeScript cho web admin từ contracts/openapi/gotogether-api.yaml.
//   node scripts/gen-api.mjs            sinh client TypeScript từ file hiện có
//   node scripts/gen-api.mjs --fetch    tải lại OpenAPI từ backend dev đang chạy rồi sinh client
// Cần: Node 22, Java 11+ (openapi-generator chạy bằng Java), mạng để npx tải công cụ lần đầu.
import { execSync } from "node:child_process";
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const spec = join(root, "contracts/openapi/gotogether-api.yaml");
const apiDocsUrl = process.env.API_DOCS_URL ?? "http://localhost:8088/api/v1/v3/api-docs.yaml";

if (process.argv.includes("--fetch")) {
  const res = await fetch(apiDocsUrl);
  if (!res.ok) throw new Error(`Không tải được ${apiDocsUrl}: ${res.status}. Backend dev đã chạy chưa?`);
  writeFileSync(spec, await res.text());
  console.log("✓ Đã cập nhật contracts/openapi/gotogether-api.yaml");
}

const gen = (generator, out, props) => {
  const cmd = `npx --yes @openapitools/openapi-generator-cli generate -i "${spec}" -g ${generator} -o "${out}" --additional-properties=${props}`;
  console.log("→", cmd);
  execSync(cmd, { stdio: "inherit", cwd: root });
};

// Mobile không sinh client từ OpenAPI: dùng retrofit + freezed khai báo theo contracts/openapi (KAN-12, docs/conventions/mobile.md).
gen("typescript-fetch", join(root, "admin-web/src/lib/api/generated"), "supportsES6=true,typescriptThreePlus=true");
console.log("Xong. Không sửa tay các thư mục generated.");
