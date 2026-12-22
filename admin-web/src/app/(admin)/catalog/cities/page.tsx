// ADM-18 Danh mục – docs/srs/ADM-18.md
import { requireScreen } from "@/lib/auth/session";
import { CityCatalogScreen } from "@/features/cities/components/CityCatalogScreen";

export default async function CityCatalogPage() {
  await requireScreen("ADM-18");
  return <CityCatalogScreen />;
}
