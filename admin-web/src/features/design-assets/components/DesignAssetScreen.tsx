"use client";

import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { PageHeader } from "@/components/layout";
import { TabPanel, Tabs } from "@/components/ui";
import { BadgeTab } from "./BadgeTab";
import { PosterTab } from "./PosterTab";

/** ADM-20: tab Tem phát triển sau (người dùng chốt 24/12/2026). Tab đang mở giữ trên URL. */
export function DesignAssetScreen() {
  const router = useRouter();
  const pathname = usePathname();
  const tab = useSearchParams().get("tab") === "badges" ? "badges" : "posters";
  return (
    <>
      <PageHeader
        title="Mẫu poster và huy hiệu"
        description="Thiết kế dùng trong app: poster cuối mùa và huy hiệu ở Bộ sưu tập."
      />
      <Tabs
        label="Mẫu poster và huy hiệu"
        items={[
          { id: "posters", label: "Mẫu poster" },
          { id: "badges", label: "Huy hiệu" },
        ]}
        value={tab}
        onValueChange={(v) =>
          router.replace(v === "posters" ? pathname : `${pathname}?tab=${v}`, { scroll: false })
        }
      >
        <TabPanel value="posters">
          <PosterTab />
        </TabPanel>
        <TabPanel value="badges">
          <BadgeTab />
        </TabPanel>
      </Tabs>
    </>
  );
}
