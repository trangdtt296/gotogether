// ADM-20 Mẫu poster, tem và huy hiệu – docs/srs/ADM-20.md
import { DesignAssetScreen } from "@/features/design-assets/components/DesignAssetScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function DesignAssetsPage() {
  await requireScreen("ADM-20");
  return <DesignAssetScreen />;
}
