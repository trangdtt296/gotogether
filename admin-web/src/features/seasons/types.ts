import type { Schema } from "@/lib/api/client";

export type Season = Schema<"AdminSeasonResponse">;

export const seasonQueryKeys = {
  list: ["admin", "seasons"] as const,
  defaults: ["admin", "seasons", "defaults"] as const,
};
export type SeasonDefaults = Schema<"SeasonDefaultsResponse">;

/** Biểu mẫu: tên tối đa 40 ký tự. */
export const SEASON_NAME_MAX = 40;
