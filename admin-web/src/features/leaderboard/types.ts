import type { Schema } from "@/lib/api/client";

export type LeaderboardEntry = Schema<"AdminLeaderboardEntry">;

export const leaderboardQueryKeys = { all: ["leaderboard"] as const };
