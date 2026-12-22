// ADM-19 Mùa chơi – docs/srs/ADM-19.md
import { requireScreen } from "@/lib/auth/session";
import { SeasonScreen } from "@/features/seasons/components/SeasonScreen";

export default async function SeasonPage() {
  await requireScreen("ADM-19");
  return <SeasonScreen />;
}
