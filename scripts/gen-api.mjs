#!/usr/bin/env node
// Cập nhật / sinh code từ contracts/openapi/gotogether-api.yaml.
//   node scripts/gen-api.mjs            sinh kiểu TypeScript cho web admin (openapi-typescript)
//   node scripts/gen-api.mjs --fetch    tải lại OpenAPI từ backend dev đang chạy rồi sinh kiểu
// Mobile không sinh từ OpenAPI: dùng retrofit + freezed khai báo theo contracts/openapi
// (docs/conventions/mobile.md). Web admin tự chạy `npm run gen:api` trước dev / build / typecheck.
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

execSync("npm run gen:api", { stdio: "inherit", cwd: join(root, "admin-web") });
console.log("✓ Đã sinh admin-web/src/lib/api/schema.d.ts. Không sửa tay file này.");
