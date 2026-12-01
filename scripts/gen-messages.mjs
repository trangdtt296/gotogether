#!/usr/bin/env node
// Sinh code mã thông báo từ contracts/messages/msg-catalog.json cho backend, mobile, web.
// Chạy: node scripts/gen-messages.mjs   (không cần cài thêm thư viện)
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const catalog = JSON.parse(readFileSync(join(root, "contracts/messages/msg-catalog.json"), "utf8"));
const msgs = catalog.messages;
const HEADER = "GENERATED FILE – không sửa tay. Nguồn: contracts/messages/msg-catalog.json. Chạy: node scripts/gen-messages.mjs";

const ident = (code) => code.replace(/-/g, "_");
const write = (rel, text) => {
  const file = join(root, rel);
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, text);
  console.log("✓", rel);
};
const jstr = (s) => JSON.stringify(String(s ?? ""));
const dstr = (s) => jstr(s).replace(/\$/g, "\\$"); // chuỗi Dart: thoát ký tự $

// ---------- Backend: enum MsgCode + errors_vi.properties ----------
write(
  "backend/src/main/java/vn/gotogether/shared/error/MsgCode.java",
  `// ${HEADER}
package vn.gotogether.shared.error;

/** Mã thông báo của SRS. Dùng trong BusinessException để FE hiện đúng thông báo. */
public enum MsgCode {
${msgs.map((m) => `  ${ident(m.code)}(${jstr(m.code)})`).join(",\n")};

  private final String code;

  MsgCode(String code) {
    this.code = code;
  }

  /** Mã dạng "MSG-17-03". */
  public String code() {
    return code;
  }
}
`,
);

const propEsc = (s) => String(s ?? "").replace(/\\/g, "\\\\").replace(/\n/g, "\\n");
write(
  "backend/src/main/resources/i18n/errors_vi.properties",
  `# ${HEADER}\n` + msgs.map((m) => `${m.code}=${propEsc(m.body)}`).join("\n") + "\n",
);

// ---------- Mobile: Dart ----------
write(
  "mobile/lib/core/messages/msg_catalog.g.dart",
  `// ${HEADER}
// ignore_for_file: constant_identifier_names, lines_longer_than_80_chars

class MsgInfo {
  const MsgInfo({required this.code, required this.screen, required this.type, required this.display, required this.title, required this.body, required this.buttons});
  final String code;
  final String screen;
  final String type;
  final String display;
  final String title;
  final String body;
  final String buttons;
}

abstract final class MsgCode {
${msgs.map((m) => `  static const ${ident(m.code)} = ${jstr(m.code)};`).join("\n")}
}

const Map<String, MsgInfo> msgCatalog = {
${msgs
  .map(
    (m) =>
      `  ${dstr(m.code)}: MsgInfo(code: ${dstr(m.code)}, screen: ${dstr(m.screen)}, type: ${dstr(m.type)}, display: ${dstr(m.display)}, title: ${dstr(m.title)}, body: ${dstr(m.body)}, buttons: ${dstr(m.buttons)}),`,
  )
  .join("\n")}
};
`,
);

// ---------- Web: TypeScript ----------
write(
  "admin-web/src/lib/messages.generated.ts",
  `// ${HEADER}
export interface MsgInfo {
  code: string;
  screen: string;
  type: string;
  display: string;
  title: string;
  body: string;
  buttons: string;
}

export const MSG_CATALOG: Record<string, MsgInfo> = {
${msgs.map((m) => `  ${jstr(m.code)}: ${JSON.stringify({ code: m.code, screen: m.screen, type: m.type, display: m.display, title: m.title, body: m.body, buttons: m.buttons })},`).join("\n")}
};
`,
);

console.log(`Đã sinh ${msgs.length} mã thông báo.`);
