#!/usr/bin/env node
// Sinh bảng vai trò / quyền Web admin từ contracts/permissions/admin-roles.json cho backend và web.
// Chạy: node scripts/gen-permissions.mjs   (không cần cài thêm thư viện)
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const { roles } = JSON.parse(readFileSync(join(root, "contracts/permissions/admin-roles.json"), "utf8"));
const HEADER =
  "GENERATED FILE – không sửa tay. Nguồn: contracts/permissions/admin-roles.json. Chạy: node scripts/gen-permissions.mjs";

for (const r of roles) {
  if (!/^[A-Z][A-Z_]*$/.test(r.code)) throw new Error(`Mã vai trò không hợp lệ: ${r.code}`);
  for (const p of r.permissions) {
    if (!/^ADM-\d{2}(:[A-Z]+)?$/.test(p)) throw new Error(`Quyền không hợp lệ ở ${r.code}: ${p}`);
  }
}

const write = (rel, text) => {
  const file = join(root, rel);
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, text);
  console.log("✓", rel);
};
const jstr = (s) => JSON.stringify(String(s ?? ""));

// ---------- Backend: enum AdminRole ----------
const javaRoles = roles
  .map((r) => {
    const doc = r.note ? `  /** ${r.note} */\n` : "";
    const perms = r.permissions.map(jstr).join(", ");
    return `${doc}  ${r.code}(${jstr(r.label)}, ${r.fullAccess}, ${r.limited}, Set.of(${perms}))`;
  })
  .join(",\n");

write(
  "backend/src/main/java/vn/gotogether/shared/security/AdminRole.java",
  `// ${HEADER}
package vn.gotogether.shared.security;

import java.util.Set;

/**
 * Vai trò Web admin và quyền theo bảng vai trò của ADM-23 (QĐ-63). Mỗi tài khoản đúng 1 vai trò
 * (ADM-23 BR-01). Tên enum trùng giá trị cột {@code admin_account.role}.
 *
 * <p>Quyền là mã màn hình ADM-xx; quyền hẹp hơn thêm hậu tố, ví dụ {@code ADM-18:VIEW} (chỉ xem),
 * {@code ADM-09:SCAN} (chỉ trang Quét voucher). API khai báo quyền cần có bằng {@link
 * RequiresPermission}.
 */
public enum AdminRole {
${javaRoles};

  private final String label;
  private final boolean fullAccess;
  private final boolean limited;
  private final Set<String> permissions;

  AdminRole(String label, boolean fullAccess, boolean limited, Set<String> permissions) {
    this.label = label;
    this.fullAccess = fullAccess;
    this.limited = limited;
    this.permissions = permissions;
  }

  /** Tên hiển thị của vai trò. */
  public String label() {
    return label;
  }

  /**
   * Có quyền {@code permission} không. Quyền đầy đủ {@code ADM-xx} bao gồm mọi quyền hẹp {@code
   * ADM-xx:...}.
   */
  public boolean has(String permission) {
    if (fullAccess) {
      return true;
    }
    if (permissions.contains(permission)) {
      return true;
    }
    int colon = permission.indexOf(':');
    return colon > 0 && permissions.contains(permission.substring(0, colon));
  }

  /** Vai trò giới hạn: không xem dữ liệu cá nhân người dùng (ADM-23 BR-01). */
  public boolean isLimited() {
    return limited;
  }
}
`,
);

// ---------- Web: kiểu + bảng quyền ----------
const union = roles.map((r) => jstr(r.code)).join(" | ");
const obj = (fn) => roles.map((r) => `  ${r.code}: ${fn(r)},`).join("\n");
const list = (codes) => `[${codes.map(jstr).join(", ")}]`;

write(
  "admin-web/src/lib/auth/roles.generated.ts",
  `// ${HEADER}

/** Vai trò Web admin (ADM-23, QĐ-63). Trùng giá trị cột admin_account.role. */
export type AdminRole = ${union};

export const ADMIN_ROLES: readonly AdminRole[] = ${list(roles.map((r) => r.code))};

export const ROLE_LABEL: Record<AdminRole, string> = {
${obj((r) => jstr(r.label))}
};

/** Vai trò có toàn quyền. */
export const FULL_ACCESS_ROLES: readonly AdminRole[] = ${list(roles.filter((r) => r.fullAccess).map((r) => r.code))};

/** Vai trò giới hạn: không xem dữ liệu cá nhân người dùng (ADM-23 BR-01). */
export const LIMITED_ROLES: readonly AdminRole[] = ${list(roles.filter((r) => r.limited).map((r) => r.code))};

/** Quyền của từng vai trò (vai trò toàn quyền để rỗng). */
export const ROLE_PERMISSIONS: Record<AdminRole, readonly string[]> = {
${obj((r) => list(r.permissions))}
};
`,
);
