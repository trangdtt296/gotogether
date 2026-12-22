#!/usr/bin/env node
// Sinh token giao diện + icon + logo từ contracts/design/ cho app Flutter và Web admin.
// Nguồn: design system GoTogether (tokens.json, icons/*.svg, logos/*.svg).
// Chạy: node scripts/gen-design-tokens.mjs   (không cần cài thêm thư viện)
import { copyFileSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { basename, dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const src = join(root, "contracts/design");
const tokens = JSON.parse(readFileSync(join(src, "tokens.json"), "utf8"));
const HEADER =
  "GENERATED FILE – không sửa tay. Nguồn: contracts/design/. Chạy: node scripts/gen-design-tokens.mjs";

const write = (rel, text) => {
  const file = join(root, rel);
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, text);
  console.log("✓", rel);
};
const copyDir = (from, to) => {
  mkdirSync(join(root, to), { recursive: true });
  for (const f of readdirSync(join(src, from)).filter((n) => n.endsWith(".svg")).sort()) {
    copyFileSync(join(src, from, f), join(root, to, f));
  }
  console.log("✓", `${to}/*.svg`);
};

const camel = (s) => s.replace(/[-.]([a-z0-9])/g, (_, c) => c.toUpperCase());
const NAME = /^[a-z][a-z0-9-]*$/;
const themes = tokens.color.themes.map((t) => t.id);
if (themes[0] !== "light" || themes[1] !== "dark") throw new Error("Cần đúng 2 theme light, dark");
const colorOf = (t, theme) => (typeof t.value === "string" ? t.value : (t.value[theme] ?? t.value.light));
for (const t of tokens.color.tokens) {
  if (!NAME.test(t.name)) throw new Error(`Tên token màu không hợp lệ: ${t.name}`);
  for (const th of themes) {
    if (!/^#([0-9a-f]{6}|[0-9a-f]{8})$/i.test(colorOf(t, th))) {
      throw new Error(`Màu ${t.name} (${th}) phải là #rrggbb hoặc #rrggbbaa`);
    }
  }
}
const families = ["spacing", "radius", "size", "shadow", "duration", "easing", "opacity"];
const list = (family) => tokens[family]?.tokens ?? [];
const styles = tokens.type.groups.flatMap((g) => g.styles.map((s) => ({ ...s, family: s.family ?? g.family })));
const px = (v) => Number.parseFloat(v);
const valueOf = (t, theme) => (typeof t.value === "string" ? t.value : t.value[theme]);

// ===================== Web: CSS custom properties =====================
const webFont = {
  display: "var(--font-nunito), " + tokens.type.families.display,
  body: "var(--font-be-vietnam-pro), " + tokens.type.families.body,
  mono: tokens.type.families.mono,
};
const cssBlock = (theme) =>
  [
    ...tokens.color.tokens.map((t) => `  --${t.name}: ${colorOf(t, theme).toLowerCase()};`),
    ...list("shadow").map((t) => `  --${t.name}: ${valueOf(t, theme)};`),
  ].join("\n");
const cssStatic = [
  ...Object.entries(webFont).map(([k, v]) => `  --font-${k}: ${v};`),
  ...families
    .filter((f) => f !== "shadow")
    .flatMap((f) => list(f).map((t) => `  --${t.name}: ${t.value};`)),
  ...styles.flatMap((s) => [
    `  --type-${s.name}: ${s.fontWeight} ${s.fontSize}/${s.lineHeight} var(--font-${s.family});`,
    `  --type-${s.name}-tracking: ${s.letterSpacing ?? "normal"};`,
  ]),
].join("\n");

write(
  "admin-web/src/styles/tokens.generated.css",
  `/* ${HEADER} */
/* Màu và bóng theo theme: sáng (mặc định) và tối ([data-theme="dark"] trên <html>). */
:root {
  color-scheme: light;
${cssBlock("light")}
${cssStatic}
}

[data-theme="dark"] {
  color-scheme: dark;
${cssBlock("dark")}
}
`,
);

// ===================== Web admin: theme riêng =====================
// Selector mạnh hơn :root; trang công khai đánh dấu data-brand="app" để giữ thương hiệu của app.
const admin = JSON.parse(readFileSync(join(src, "admin-theme.json"), "utf8"));
const adminVars = [
  ...Object.entries(admin.fonts).map(([k, v]) => [`font-${k}`, v]),
  ...Object.entries(admin.color),
  ...Object.entries(admin.radius),
  ...Object.entries(admin.shadow),
];
write(
  "admin-web/src/styles/admin-theme.generated.css",
  `/* ${HEADER} */
:root:not(:has([data-brand="app"])) {
${adminVars.map(([k, v]) => `  --${k}: ${v};`).join("\n")}
}
`,
);

// ===================== Web: icon dạng JSX =====================
const ATTR = /([\w-]+)="([^"]*)"/g;
const iconFiles = readdirSync(join(src, "icons")).filter((n) => n.endsWith(".svg")).sort();
const iconNames = iconFiles.map((f) => basename(f, ".svg"));
const jsxIcon = (file) => {
  const svg = readFileSync(join(src, "icons", file), "utf8");
  const inner = svg.replace(/^<svg[^>]*>/, "").replace(/<\/svg>\s*$/, "");
  return [...inner.matchAll(/<(path|circle|rect)([^>]*?)\/?>(?:<\/\1>)?/g)]
    .map(([, tag, attrs]) => {
      const props = [...attrs.matchAll(ATTR)]
        .map(([, k, v]) => `${camel(k)}="${/^#/.test(v) ? "currentColor" : v}"`)
        .join(" ");
      return `<${tag} ${props} />`;
    })
    .join("");
};
write(
  "admin-web/src/components/ui/Icon/icons.generated.tsx",
  `// ${HEADER}
// Bộ icon nền tảng: lưới 24×24, nét 2px, đầu bo tròn; màu theo currentColor.

export type IconName = ${iconNames.map((n) => JSON.stringify(n)).join(" | ")};

export const ICON_NAMES: readonly IconName[] = [${iconNames.map((n) => JSON.stringify(n)).join(", ")}];

export const ICON_SHAPES: Record<IconName, React.ReactNode> = {
${iconFiles.map((f) => `  ${JSON.stringify(basename(f, ".svg"))}: <>${jsxIcon(f)}</>,`).join("\n")}
};
`,
);
copyDir("logos", "admin-web/public/brand");

// ===================== Mobile: Dart =====================
const dartColor = (hex) => {
  const h = hex.slice(1).toUpperCase();
  return `Color(0x${h.length === 8 ? h.slice(6) + h.slice(0, 6) : "FF" + h})`;
};
const num = (v) => {
  const n = px(v);
  return Number.isInteger(n) ? `${n}.0` : `${n}`;
};
const ms = (v) => Math.round(px(v));
const splitTop = (s) => {
  const out = [];
  let depth = 0;
  let cur = "";
  for (const ch of s) {
    if (ch === "(") depth++;
    if (ch === ")") depth--;
    if (ch === "," && depth === 0) {
      out.push(cur.trim());
      cur = "";
    } else cur += ch;
  }
  if (cur.trim()) out.push(cur.trim());
  return out;
};
const dartShadow = (css) => {
  if (css === "none") return "<BoxShadow>[]";
  const items = splitTop(css).map((part) => {
    const m = /^(-?[\d.]+)(?:px)? (-?[\d.]+)(?:px)? (-?[\d.]+)(?:px)?(?: (-?[\d.]+)(?:px)?)? rgba\(([^)]+)\)$/.exec(part);
    if (!m) throw new Error(`Không đọc được shadow: ${part}`);
    const [r, g, b, a] = m[5].split(",").map((x) => Number.parseFloat(x));
    const alpha = Math.round(a * 255).toString(16).padStart(2, "0");
    const rgb = [r, g, b].map((x) => x.toString(16).padStart(2, "0")).join("");
    const spread = m[4] ? `, spreadRadius: ${num(m[4])}` : "";
    return `BoxShadow(color: Color(0x${(alpha + rgb).toUpperCase()}), offset: Offset(${num(m[1])}, ${num(m[2])}), blurRadius: ${num(m[3])}${spread})`;
  });
  return `[${items.join(", ")}]`;
};
const doc = (u) => (u ? `  /// ${u.replace(/\n/g, " ")}\n` : "");
const cname = (t) => camel(t.name);
const strip = (prefix) => (t) => camel(t.name.replace(prefix, "")).replace(/^(\d)/, "s$1");
const colors = tokens.color.tokens;

const colorClass = `/// Màu theo theme (${colors.length} token). Đọc trong widget: \`context.gt.surfacePage\`.
@immutable
class GtColors extends ThemeExtension<GtColors> {
  const GtColors({
${colors.map((t) => `    required this.${cname(t)},`).join("\n")}
  });

${colors.map((t) => `${doc(t.usage)}  final Color ${cname(t)};`).join("\n\n")}

  static const light = GtColors(
${colors.map((t) => `    ${cname(t)}: ${dartColor(colorOf(t, "light"))},`).join("\n")}
  );

  static const dark = GtColors(
${colors.map((t) => `    ${cname(t)}: ${dartColor(colorOf(t, "dark"))},`).join("\n")}
  );

  @override
  GtColors copyWith({
${colors.map((t) => `    Color? ${cname(t)},`).join("\n")}
  }) => GtColors(
${colors.map((t) => `    ${cname(t)}: ${cname(t)} ?? this.${cname(t)},`).join("\n")}
  );

  @override
  GtColors lerp(GtColors? other, double t) {
    if (other == null) return this;
    return GtColors(
${colors.map((c) => `      ${cname(c)}: Color.lerp(${cname(c)}, other.${cname(c)}, t)!,`).join("\n")}
    );
  }
}`;

const shadowTokens = list("shadow");
const shadowClass = `/// Bóng đổ theo theme. Đọc trong widget: \`context.gtShadows.card\`.
@immutable
class GtShadows extends ThemeExtension<GtShadows> {
  const GtShadows({
${shadowTokens.map((t) => `    required this.${strip("shadow-")(t)},`).join("\n")}
  });

${shadowTokens.map((t) => `${doc(t.usage)}  final List<BoxShadow> ${strip("shadow-")(t)};`).join("\n\n")}

  static const light = GtShadows(
${shadowTokens.map((t) => `    ${strip("shadow-")(t)}: ${dartShadow(valueOf(t, "light"))},`).join("\n")}
  );

  static const dark = GtShadows(
${shadowTokens.map((t) => `    ${strip("shadow-")(t)}: ${dartShadow(valueOf(t, "dark"))},`).join("\n")}
  );

  @override
  GtShadows copyWith() => this;

  @override
  GtShadows lerp(GtShadows? other, double t) => t < 0.5 ? this : (other ?? this);
}`;

const constClass = (name, comment, family, prefix, type, fmt) => `/// ${comment}
abstract final class ${name} {
${list(family)
  .map((t) => `${doc(t.usage)}  static const ${type === "Cubic" || type === "Duration" ? "" : `${type} `}${strip(prefix)(t)} = ${fmt(t.value)};`)
  .join("\n\n")}
}`;
const cubic = (v) => {
  const m = /cubic-bezier\(([^)]+)\)/.exec(v);
  return `Cubic(${m[1].split(",").map((x) => num(x.trim())).join(", ")})`;
};

const fontName = { display: "Nunito", body: "Be Vietnam Pro", mono: "monospace" };
const textClass = `/// Kiểu chữ (Nunito cho tiêu đề / nhãn nút / số, Be Vietnam Pro cho nội dung). Màu lấy từ GtColors.
abstract final class GtTextStyles {
${styles
  .map((s) => {
    const size = px(s.fontSize);
    const tracking = s.letterSpacing ? `, letterSpacing: ${+(px(s.letterSpacing) * size).toFixed(2)}` : "";
    const height = +(px(s.lineHeight) / size).toFixed(4);
    return `${doc(`${s.fontSize}/${s.lineHeight} · ${s.fontWeight}. ${s.usage ?? ""}`)}  static const ${camel(s.name)} = TextStyle(fontFamily: GtFonts.${s.family}, fontSize: ${num(s.fontSize)}, height: ${height}, fontWeight: FontWeight.w${s.fontWeight}${tracking});`;
  })
  .join("\n\n")}
}`;

const iconEnum = `/// Bộ icon nền tảng (lưới 24, nét 2px). Vẽ bằng \`GtIcon(GtIconName.home)\`.
enum GtIconName {
${iconNames.map((n) => `  ${camel(n)}('assets/design/icons/${n}.svg')`).join(",\n")};

  const GtIconName(this.asset);

  final String asset;
}`;

const logoFiles = readdirSync(join(src, "logos")).filter((n) => n.endsWith(".svg")).sort();
const logoClass = `/// Tệp logo (con tem GoTogether). Dùng qua widget GtLogo.
abstract final class GtLogoAssets {
${logoFiles.map((f) => `  static const ${camel(basename(f, ".svg"))} = 'assets/design/logos/${f}';`).join("\n")}
}`;

write(
  "mobile/lib/design_system/tokens/gt_tokens.g.dart",
  `// ${HEADER}
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs

import 'package:material_ui/material_ui.dart';

/// Tên họ font khai báo trong pubspec.yaml (nhúng .ttf để chạy được khi không có mạng).
abstract final class GtFonts {
${Object.entries(fontName).map(([k, v]) => `  static const ${k} = '${v}';`).join("\n")}
}

${colorClass}

${shadowClass}

${constClass("GtSpace", "Khoảng cách, thang 4pt.", "spacing", "space-", "double", num)}

${constClass("GtRadius", "Bo góc.", "radius", "radius-", "double", num)}

${constClass("GtSize", "Chiều cao control, cỡ icon, khung.", "size", "size-", "double", num)}

${constClass("GtDurations", "Thời lượng chuyển động.", "duration", "duration-", "Duration", (v) => `Duration(milliseconds: ${ms(v)})`)}

${constClass("GtEasing", "Đường cong chuyển động.", "easing", "easing-", "Cubic", cubic)}

${constClass("GtOpacity", "Độ mờ.", "opacity", "opacity-", "double", num)}

${textClass}

${iconEnum}

${logoClass}
`,
);
copyDir("icons", "mobile/assets/design/icons");
copyDir("logos", "mobile/assets/design/logos");
