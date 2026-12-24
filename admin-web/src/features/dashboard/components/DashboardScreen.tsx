"use client";

import { keepPreviousData, useMutation, useQuery } from "@tanstack/react-query";
import Link from "next/link";
import type { ReactNode } from "react";
import { StatCard, StatCardGroup, type StatCardProps } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Banner, Button, Dropdown, Skeleton } from "@/components/ui";
import {
  formatMonth,
  formatNumber,
  formatRate,
  weekChange,
  type Dashboard,
} from "@/features/dashboard/format";
import { formatVnDateTime, toVnLocal } from "@/features/legal/effective-time";
import { AdminTodoCard } from "@/features/operations/components/AdminTodoCard";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { API_PROXY_PATH } from "@/lib/env";
import { NetworkError, toApiError } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { msgButtons, requireMsg } from "@/lib/messages";
import { AgeGenderCard } from "./AgeGenderCard";
import { GoKillCard } from "./GoKillCard";
import { WeekChart } from "./WeekChart";
import styles from "./dashboard.module.css";

const FILTER_KEYS = ["cityId", "seasonId", "month"] as const;

/** ADM-02 Dashboard go/kill: chỉ đọc (BR-04), bộ lọc giữ trên URL. */
export function DashboardScreen() {
  const list = useListParams(FILTER_KEYS);
  const { filters } = list.params;
  const canExport = useCan("ADM-02");
  const query = {
    cityId: filters.cityId ? Number(filters.cityId) : undefined,
    seasonId: filters.seasonId ? Number(filters.seasonId) : undefined,
    month: filters.month,
  };

  const dashboard = useQuery({
    queryKey: ["dashboard", query],
    queryFn: () => unwrap(api.GET("/admin/dashboard", { params: { query } })),
    placeholderData: keepPreviousData,
    // BR-04: máy chủ đã dùng lại kết quả trong 5 phút
    staleTime: 0,
  });
  const data = dashboard.data;

  // A1, AC-03
  const exportExcel = useMutation({
    mutationFn: async () => {
      const search = new URLSearchParams(
        Object.entries(query).flatMap(([k, v]) => (v ? [[k, String(v)]] : [])),
      );
      const response = await fetch(`${API_PROXY_PATH}/admin/dashboard/export?${search}`).catch(
        () => {
          throw new NetworkError();
        },
      );
      if (!response.ok) throw toApiError(response.status, await response.json().catch(() => null));
      const url = URL.createObjectURL(await response.blob());
      const link = document.createElement("a");
      link.href = url;
      link.download = `gotogether-dashboard-${data?.month}.xlsx`;
      link.click();
      URL.revokeObjectURL(url);
    },
  });

  // E2
  const failed = dashboard.error
    ? { error: dashboard.error, retry: () => void dashboard.refetch() }
    : exportExcel.error && { error: exportExcel.error, retry: () => exportExcel.mutate() };
  const failure =
    failed && requireMsg(failed.error instanceof NetworkError ? "MSG-A02-02" : "MSG-A02-03");

  const city = data?.cityId ? String(data.cityId) : "";
  const season = data?.seasonId ? String(data.seasonId) : "";

  return (
    <>
      <PageHeader
        title="Dashboard go/kill"
        description={data && `Số liệu tính lúc ${formatVnDateTime(data.calculatedAt)}.`}
        actions={
          canExport && (
            <Button
              variant="secondary"
              loading={exportExcel.isPending}
              disabled={!data}
              onClick={() => exportExcel.mutate()}
            >
              Xuất Excel
            </Button>
          )
        }
      />
      <div className={styles.stack}>
        {failed && failure && (
          <Banner
            tone="danger"
            title={failure.title}
            action={
              <Button variant="secondary" onClick={failed.retry}>
                {msgButtons(failure)[0]}
              </Button>
            }
          >
            {failure.body}
          </Banner>
        )}
        {/* BR-06, QĐ-82: chỉ vai trò Quản trị, chỉ hiện khi có việc */}
        <AdminTodoCard />

        <div className={styles.toolbar}>
          <Filter label="Thành phố">
            <Dropdown
              aria-label="Thành phố"
              className={styles.select}
              placeholder="Tất cả thành phố"
              clearable
              value={city}
              // AC-01: mùa và tháng của thành phố cũ không còn đúng
              onValueChange={(cityId) => list.setFilters({ cityId })}
              options={(data?.cities ?? []).map((c) => ({ value: String(c.id), label: c.name }))}
            />
          </Filter>
          <Filter label="Mùa">
            {/* Mỗi thành phố có mùa riêng nên phải chọn thành phố trước */}
            <Dropdown
              aria-label="Mùa"
              className={styles.select}
              disabled={!city}
              placeholder={city ? "Chưa có mùa" : "Chọn thành phố để lọc mùa"}
              emptyText="Thành phố này chưa có mùa nào bắt đầu"
              value={season}
              onValueChange={(seasonId) => list.setFilters({ cityId: city, seasonId })}
              options={(data?.seasons ?? []).map((s) => ({
                value: String(s.id),
                label: s.running ? `${s.name} (đang chạy)` : s.name,
              }))}
            />
          </Filter>
          <Filter label="Tháng">
            <Dropdown
              aria-label="Tháng"
              className={styles.month}
              value={data?.month ?? ""}
              onValueChange={(month) => list.setFilters({ cityId: city, seasonId: season, month })}
              options={(data?.months ?? []).map((m) => ({
                value: m,
                label: `Tháng ${formatMonth(m)}`,
              }))}
            />
          </Filter>
        </div>

        {dashboard.isLoading && (
          <div className={styles.stack} aria-busy>
            <Skeleton height={280} />
            <StatCardGroup loading />
          </div>
        )}
        {data && <Figures data={data} />}
      </div>
    </>
  );
}

function Filter({ label, children }: { label: string; children: ReactNode }) {
  return (
    <label className={styles.filter}>
      <span>{label}</span>
      {children}
    </label>
  );
}

function Figures({ data }: { data: Dashboard }) {
  const empty = requireMsg("MSG-A02-01").body;
  const week = data.weeks.at(-1);
  const today = toVnLocal(data.calculatedAt).slice(0, 10);
  const currentWeek = week && week.startDate <= today && today <= week.endDate;
  return (
    <>
      <div className={styles.main}>
        <GoKillCard data={data} />
        <WeekChart weeks={data.weeks} />
      </div>
      <div className={styles.cards}>
        <LinkedStat
          screen="ADM-17"
          href="/groups"
          icon="group"
          tone="info"
          label={currentWeek ? "Nhóm hoạt động tuần này" : "Nhóm hoạt động tuần cuối"}
          value={week ? formatNumber(week.groups) : null}
          emptyText={empty}
          meta={week && weekChange(week.groups, data.previousWeekGroups)}
        />
        <LinkedStat
          screen="ADM-27"
          href={
            data.cityId
              ? `/leaderboard?cityId=${data.cityId}${data.seasonId ? `&seasonId=${data.seasonId}` : ""}`
              : "/leaderboard"
          }
          icon="check"
          tone="success"
          label="Lượt hoàn thành"
          value={data.completions > 0 ? formatNumber(data.completions) : null}
          emptyText={empty}
          meta="Trong tháng"
        />
        <LinkedStat
          screen="ADM-03"
          href="/missions"
          icon="pin"
          tone="action"
          label="Tỷ lệ hoàn thành nhiệm vụ"
          value={
            data.attemptedMissions > 0
              ? formatRate((data.completedMissions * 100) / data.attemptedMissions)
              : null
          }
          emptyText={empty}
          meta={`${formatNumber(data.completedMissions)} / ${formatNumber(data.attemptedMissions)} lần nhóm check-in`}
        />
        <LinkedStat
          screen="ADM-16"
          href="/users"
          icon="profile"
          tone="info"
          label="Người dùng mới"
          value={formatNumber(data.newUsers)}
          meta="Hoàn tất hồ sơ trong tháng"
        />
      </div>
      <AgeGenderCard ages={data.ages} />
    </>
  );
}

/** AC-02: vai trò vào được màn liên quan thì bấm được thẻ. */
function LinkedStat({ screen, href, ...card }: StatCardProps & { screen: string; href: string }) {
  const allowed = useCan(screen);
  if (!allowed) return <StatCard {...card} />;
  return (
    <Link href={href} className={styles.cardLink}>
      <StatCard {...card} />
    </Link>
  );
}
