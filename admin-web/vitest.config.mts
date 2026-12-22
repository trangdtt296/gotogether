import { defineConfig, loadEnv } from "vite";
import { defineConfig as defineVitestConfig, mergeConfig } from "vitest/config";
import react from "@vitejs/plugin-react";
import { fileURLToPath } from "node:url";

export default mergeConfig(
  defineConfig({ plugins: [react()] }),
  defineVitestConfig({
    test: {
      environment: "jsdom",
      globals: true,
      setupFiles: ["./vitest.setup.ts"],
      include: ["src/**/*.test.{ts,tsx}"],
      // Dùng chung biến của máy dev (.env.development), giống `next dev`
      env: loadEnv("development", process.cwd(), ""),
    },
    resolve: {
      alias: { "@": fileURLToPath(new URL("./src", import.meta.url)) },
    },
  }),
);
