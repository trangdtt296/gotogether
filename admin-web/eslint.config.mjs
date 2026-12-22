import { defineConfig, globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

// Next.js 16: eslint-config-next xuất sẵn flat config, không cần FlatCompat.
export default defineConfig([
  ...nextVitals,
  ...nextTs,
  {
    rules: {
      // Import khác thư mục dùng alias "@/..." (= src/...), không dùng "../"
      "no-restricted-imports": [
        "error",
        { patterns: [{ group: ["../*"], message: 'Dùng "@/..." thay cho "../" (vd "@/lib/http").' }] },
      ],
    },
  },
  globalIgnores([
    ".next/**",
    "node_modules/**",
    "next-env.d.ts",
    // File sinh tự động
    "src/lib/api/schema.d.ts",
    "src/lib/messages.generated.ts",
    "src/lib/auth/roles.generated.ts",
    "src/components/ui/Icon/icons.generated.tsx",
  ]),
]);
