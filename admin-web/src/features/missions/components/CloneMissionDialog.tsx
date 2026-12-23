"use client";

import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Dialog, Select, toast } from "@/components/ui";
import type { Mission } from "@/features/missions/types";
import { api, unwrap } from "@/lib/api/client";
import { ApiError } from "@/lib/http";

/** ADM-03 A1, AC-02: chọn thành phố đích, tạo bản Nháp mới (BR-01). */
export function CloneMissionDialog({
  mission,
  cities,
  onClose,
  onCloned,
}: {
  mission: Mission;
  cities: { id: number; name: string }[];
  onClose: () => void;
  onCloned: () => void;
}) {
  const [cityId, setCityId] = useState("");
  const clone = useMutation({
    mutationFn: () =>
      unwrap(
        api.POST("/admin/missions/{id}/clone", {
          params: { path: { id: mission.id } },
          body: { cityId: Number(cityId) },
        }),
      ),
    onSuccess: (created) => {
      toast({
        tone: "success",
        title: `Đã tạo bản nháp ${created.code} ở ${created.cityName}.`,
      });
      onCloned();
    },
    onError: (error) => {
      // Mất mạng, 5xx, hết phiên đã báo chung
      if (error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status)) {
        toast({ tone: "danger", title: error.displayMessage ?? "Không nhân bản được." });
      }
    },
  });

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && !clone.isPending && onClose()}
      title="Nhân bản nhiệm vụ"
      description={
        mission.type === "SINGLE_POINT"
          ? `${mission.code} – ${mission.title}. Bản mới là Nháp. Sang thành phố khác thì cần chọn lại địa điểm.`
          : `${mission.code} – ${mission.title}. Bản mới là Nháp.`
      }
      actions={
        <>
          <Button variant="secondary" disabled={clone.isPending} onClick={onClose}>
            Hủy
          </Button>
          <Button disabled={!cityId} loading={clone.isPending} onClick={() => clone.mutate()}>
            Nhân bản
          </Button>
        </>
      }
    >
      <Select
        id="clone-city"
        label="Thành phố đích"
        placeholder="Chọn thành phố"
        emptyText="Chưa có thành phố nào"
        options={cities.map((c) => ({
          value: String(c.id),
          label: c.id === mission.cityId ? `${c.name} (thành phố hiện tại)` : c.name,
        }))}
        value={cityId}
        onValueChange={setCityId}
      />
    </Dialog>
  );
}
