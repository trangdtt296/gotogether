// ADM-27 Bảng xếp hạng – docs/srs/ADM-27.md
import { requireScreen } from "@/lib/auth/session";
import { LeaderboardScreen } from "@/features/leaderboard/components/LeaderboardScreen";

export default async function LeaderboardPage() {
  await requireScreen("ADM-27");
  return <LeaderboardScreen />;
}
