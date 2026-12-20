"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import dynamic from "next/dynamic";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { PageHeader } from "@/components/layout";
import {
  Badge,
  Banner,
  Button,
  Card,
  Checkbox,
  Dialog,
  RadioGroup,
  Skeleton,
  Textarea,
  toast,
} from "@/components/ui";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { DIFFICULTY_LABEL } from "@/features/missions/types";
import { PROPOSAL_STATUS, proposalQueryKeys } from "@/features/proposals/status";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { ApiError, errorMessageOf, NetworkError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import styles from "./proposals.module.css";

const MissionLocationMap = dynamic(
  () => import("@/features/missions/components/MissionLocationMap"),
  { ssr: false, loading: () => <Skeleton height="100%" /> },
);

/** Báo "còn đang mở" để giữ đánh dấu; máy chủ tự bỏ sau 2 phút không báo (ADM-06 BR-03). */
const HEARTBEAT_MS = 30_000;

const NOTE_MIN = 10;
const NOTE_MAX = 300;

type Decision = Schema<"ProposalDecisionRequest">["decision"];
type ChecklistItem = NonNullable<Schema<"ProposalDecisionRequest">["checklist"]>[number];

// ADM-07 luồng chính 2
const CHECKLIST: { value: ChecklistItem; label: string }[] = [
  { value: "SAFE", label: "An toàn" },
  { value: "LEGAL", label: "Hợp pháp" },
  { value: "AGE_16", label: "Phù hợp mọi lứa tuổi từ 16" },
  { value: "NO_HIDDEN_ADS", label: "Không quảng cáo trá hình" },
  { value: "VERIFIABLE", label: "Kiểm tra được bằng GPS + ảnh kép" },
];

const DECISIONS = [
  { value: "APPROVE", label: "Duyệt (tạo nhiệm vụ Nháp)" },
  { value: "NEEDS_INFO", label: "Cần bổ sung" },
  { value: "REJECT", label: "Từ chối" },
];

/** ADM-07 Duyệt đề xuất: nội dung bên trái, checklist và quyết định bên phải. */
export function ProposalReviewScreen({ id }: { id: number }) {
  const router = useRouter();
  const queryClient = useQueryClient();
  const [checked, setChecked] = useState<ChecklistItem[]>([]);
  const [decision, setDecision] = useState<Decision | "">("");
  const [note, setNote] = useState("");
  const [errors, setErrors] = useState<{ note?: string; checklist?: string }>({});
  const path = { proposalId: id };

  const proposal = useQuery({
    queryKey: [...proposalQueryKeys.all, "review", id],
    queryFn: () => unwrap(api.POST("/admin/proposals/{proposalId}/review", { params: { path } })),
    refetchInterval: HEARTBEAT_MS,
    staleTime: 0,
    gcTime: 0,
  });

  // Rời màn thì gỡ đánh dấu; lỗi thì thôi, máy chủ tự hết hạn
  useEffect(
    () => () => {
      void api
        .DELETE("/admin/proposals/{proposalId}/review", { params: { path: { proposalId: id } } })
        .catch(() => {});
    },
    [id],
  );

  const back = () => {
    void queryClient.invalidateQueries({ queryKey: proposalQueryKeys.all });
    router.push("/proposals");
  };

  const decide = useMutation({
    mutationFn: (body: Schema<"ProposalDecisionRequest">) =>
      unwrap(api.POST("/admin/proposals/{proposalId}/decision", { params: { path }, body })),
    onSuccess: (result, body) => {
      toast({ tone: "success", title: "Đã lưu quyết định." });
      // A1: mở ADM-04 để hoàn thiện nhiệm vụ Nháp
      if (body.decision === "APPROVE" && result.missionId) {
        void queryClient.invalidateQueries({ queryKey: proposalQueryKeys.all });
        router.push(`/missions/${result.missionId}`);
      } else {
        back();
      }
    },
    onError: (error) => {
      if (!(error instanceof ApiError)) return;
      if (error.code === "MSG-A07-01") setErrors({ note: error.displayMessage });
      if (error.code === "MSG-A07-04") setErrors({ checklist: error.displayMessage });
    },
  });

  // E2
  const handled =
    decide.error instanceof ApiError && decide.error.code === "MSG-A07-02" ? decide.error : null;

  const submit = () => {
    if (!decision) return;
    const approve = decision === "APPROVE";
    const length = note.trim().length;
    const next = {
      // V-02
      checklist:
        approve && checked.length < CHECKLIST.length ? requireMsg("MSG-A07-04").body : undefined,
      // V-01, E1
      note:
        !approve && (length < NOTE_MIN || length > NOTE_MAX)
          ? requireMsg("MSG-A07-01").body
          : undefined,
    };
    setErrors(next);
    if (next.checklist || next.note) return;
    decide.mutate({ decision, note: approve ? null : note.trim(), checklist: checked });
  };

  const header = (
    <PageHeader
      title="Duyệt đề xuất"
      actions={
        <Button variant="secondary" onClick={back}>
          Về hàng chờ
        </Button>
      }
    />
  );

  const p = proposal.data;
  if (!p) {
    return (
      <>
        {header}
        {proposal.error ? (
          <Banner
            tone="danger"
            action={
              <Button variant="secondary" onClick={() => void proposal.refetch()}>
                Thử lại
              </Button>
            }
          >
            {proposal.error instanceof NetworkError
              ? requireMsg("MSG-A07-03").body
              : errorMessageOf(proposal.error)}
          </Banner>
        ) : (
          <Skeleton height="320px" />
        )}
      </>
    );
  }

  // BR-01: chỉ Đã gửi mới ra quyết định được; ADM-06 BR-03: người khác đang giữ thì chỉ xem
  const open = p.status === "SUBMITTED";
  const locked = !open || !!p.viewerName;
  const status = PROPOSAL_STATUS[p.status];
  const rows: [string, React.ReactNode][] = [
    ["Mô tả", p.description],
    ["Thành phố", p.cityName],
    ["Địa điểm", p.free ? "Tự do trong thành phố" : p.address],
    ["Độ khó gợi ý", p.difficulty ? DIFFICULTY_LABEL[p.difficulty] : "Không chọn"],
    ["Người gửi", `${p.senderName} · ${p.approvedCount} đề xuất đã được duyệt`],
    [
      "Gửi lúc",
      formatVnDateTime(p.sentAt) + (p.resubmitCount > 0 ? ` · gửi lại ${p.resubmitCount} lần` : ""),
    ],
  ];

  return (
    <>
      {header}
      <div className={styles.stack}>
        {/* E3 */}
        {decide.error instanceof NetworkError && (
          <Banner
            tone="danger"
            title={requireMsg("MSG-A07-03").title}
            action={
              <Button variant="secondary" onClick={submit}>
                Thử lại
              </Button>
            }
          >
            {requireMsg("MSG-A07-03").body}
          </Banner>
        )}
        {decide.error instanceof ApiError && !decide.error.code && decide.error.status === 409 && (
          <Banner tone="warning">{decide.error.detail}</Banner>
        )}
        {open && p.viewerName && (
          <Banner tone="warning">
            Đang được {p.viewerName} xem. Bạn chỉ xem, chưa ra quyết định được.
          </Banner>
        )}

        <div className={styles.review}>
          <Card title={p.title}>
            <div className={styles.fields}>
              <span>
                <Badge tone={status.tone}>{status.label}</Badge>
              </span>
              <dl className={styles.details}>
                {rows.map(([label, value]) => (
                  <div key={label}>
                    <dt>{label}</dt>
                    <dd>{value}</dd>
                  </div>
                ))}
              </dl>
              {p.latitude != null && p.longitude != null && (
                <div className={styles.mapFrame}>
                  <MissionLocationMap
                    boundary={null}
                    point={{ latitude: p.latitude, longitude: p.longitude }}
                    radiusM={0}
                    disabled
                    label="Địa điểm người chơi đề xuất"
                    onPick={() => {}}
                  />
                </div>
              )}
            </div>
          </Card>

          <Card title={open ? "Quyết định" : "Kết quả"}>
            {open ? (
              <div className={styles.fields}>
                <fieldset className={styles.checklist} disabled={locked}>
                  <legend>
                    1. Checklist duyệt
                    <span className={styles.progress}>
                      {checked.length}/{CHECKLIST.length}
                    </span>
                  </legend>
                  <p className={styles.hint}>Tích đủ cả {CHECKLIST.length} mục mới duyệt được.</p>
                  {CHECKLIST.map((item) => (
                    <Checkbox
                      key={item.value}
                      label={item.label}
                      checked={checked.includes(item.value)}
                      disabled={locked}
                      onCheckedChange={(on) => {
                        setChecked((current) =>
                          on ? [...current, item.value] : current.filter((v) => v !== item.value),
                        );
                        setErrors((e) => ({ ...e, checklist: undefined }));
                      }}
                    />
                  ))}
                  {errors.checklist && (
                    <p role="alert" className={styles.error}>
                      {errors.checklist}
                    </p>
                  )}
                </fieldset>
                <div className={styles.decision}>
                  <p className={styles.sectionTitle}>2. Chọn một kết quả</p>
                  <RadioGroup
                    aria-label="Quyết định"
                    value={decision}
                    onValueChange={(v) => {
                      setDecision(v as Decision);
                      setErrors({});
                    }}
                    options={DECISIONS.map((d) => ({ ...d, disabled: locked }))}
                  />
                </div>
                {(decision === "NEEDS_INFO" || decision === "REJECT") && (
                  <Textarea
                    name="note"
                    label={decision === "REJECT" ? "Lý do từ chối" : "Ghi chú cho người gửi"}
                    required
                    rows={4}
                    maxLength={NOTE_MAX}
                    hint={`${note.trim().length}/${NOTE_MAX} ký tự. Người gửi sẽ đọc được.`}
                    error={errors.note}
                    value={note}
                    onChange={(e) => {
                      setNote(e.target.value);
                      setErrors((current) => ({ ...current, note: undefined }));
                    }}
                  />
                )}
                {/* AC-01 */}
                <Button onClick={submit} disabled={locked || !decision} loading={decide.isPending}>
                  Xác nhận
                </Button>
              </div>
            ) : (
              <div className={styles.fields}>
                <p>Đề xuất đã ở trạng thái “{status.label}”.</p>
                {p.reviewerNote && <p>Ghi chú đã gửi: {p.reviewerNote}</p>}
                {p.missionId && (
                  <Button
                    variant="secondary"
                    onClick={() => router.push(`/missions/${p.missionId}`)}
                  >
                    Mở nhiệm vụ
                  </Button>
                )}
              </div>
            )}
          </Card>
        </div>
      </div>

      {handled && (
        <Dialog
          open
          dismissible={false}
          onOpenChange={() => {}}
          icon="warning"
          tone="warning"
          title={requireMsg("MSG-A07-02").title ?? ""}
          description={handled.displayMessage}
          actions={
            <Button
              onClick={() => {
                decide.reset();
                void proposal.refetch();
              }}
            >
              Tải lại
            </Button>
          }
        />
      )}
    </>
  );
}
