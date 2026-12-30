"use client";

import { useSearchParams } from "next/navigation";
import { replaceQuery } from "@/lib/list/use-url-state";
import { PageHeader } from "@/components/layout";
import { TabPanel, Tabs } from "@/components/ui";
import { BadgeTab } from "./BadgeTab";
import { PosterTab } from "./PosterTab";
import { StampTab } from "./StampTab";

const TABS = [
  { id: "posters", label: "Mẫu poster" },
  { id: "stamps", label: "Tem" },
  { id: "badges", label: "Huy hiệu" },
];

/** ADM-20. Tab đang mở giữ trên URL. */
export function DesignAssetScreen() {
  const param = useSearchParams().get("tab");
  const tab = TABS.find((t) => t.id === param)?.id ?? "posters";
  return (
    <>
      <PageHeader
        title="Mẫu poster, tem và huy hiệu"
        description="Thiết kế dùng trong app: poster cuối mùa, hình tem của nhiệm vụ và huy hiệu ở Bộ sưu tập."
      />
      <Tabs
        label="Mẫu poster, tem và huy hiệu"
        items={TABS}
        value={tab}
        onValueChange={(v) => replaceQuery(v === "posters" ? "" : `tab=${v}`)}
      >
        <TabPanel value="posters">
          <PosterTab />
        </TabPanel>
        <TabPanel value="stamps">
          <StampTab />
        </TabPanel>
        <TabPanel value="badges">
          <BadgeTab />
        </TabPanel>
      </Tabs>
    </>
  );
}
