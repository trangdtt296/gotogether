"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useMemo, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { FormRootError, RichTextEditor } from "@/components/form";
import {
  Banner,
  Button,
  Card,
  Checkbox,
  ConfirmDialog,
  EmptyState,
  Icon,
  Input,
  Skeleton,
  Textarea,
  toast,
} from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { formatNumber } from "@/lib/format";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { htmlHasText, toEditorHtml } from "@/features/legal/content";
import {
  formatVnDateTime,
  suggestEffectiveAt,
  toVnLocal,
  vnLocalToIso,
} from "@/features/legal/effective-time";
import { confirmPublishMsg, LEGAL_MSG, legalConfirm, legalMsg } from "@/features/legal/messages";
import {
  legalDocumentByType,
  legalPaths,
  legalQueryKey,
  type LegalDocumentDraft,
  type LegalDocumentOverview,
  type LegalDocumentType,
} from "@/features/legal/types";
import { LegalPreviewDialog } from "./LegalPreviewDialog";
import styles from "./legal.module.css";

/** V-01: tóm tắt ≤ 300 ký tự, 10–300 khi bắt đồng ý lại (máy chủ kiểm tra lại). */
const SUMMARY_MIN = 10;
const SUMMARY_MAX = 300;

/** Chiều cao thanh nút dính của trang: thanh công cụ soạn thảo dính ngay dưới. */
const HEADER_HEIGHT = 72;

const FIELDS = ["content", "changeSummary", "effectiveAt", "requireReconsent"] as const;

interface Values {
  /** HTML từ trình soạn thảo. */
  content: string;
  changeSummary: string;
  /** datetime-local giờ Việt Nam. */
  effectiveAt: string;
  requireReconsent: boolean;
}

/** Kiểm tra trước khi đăng (AC-01): V-01, V-02, MSG-A26-04. Lưu nháp thì không kiểm tra. */
function publishIssues(v: Values, overview: LegalDocumentOverview) {
  const issues: { field: keyof Values; message: string }[] = [];
  const required = legalMsg("contentRequired"); // MSG-A26-02
  if (!htmlHasText(v.content)) issues.push({ field: "content", message: required });
  const summary = v.changeSummary.trim().length;
  if (summary > SUMMARY_MAX || (v.requireReconsent && summary < SUMMARY_MIN)) {
    issues.push({ field: "changeSummary", message: required });
  }
  const latest = overview.versions[0];
  const iso = vnLocalToIso(v.effectiveAt);
  if (!iso || new Date(iso) <= new Date()) {
    issues.push({ field: "effectiveAt", message: legalMsg("effectiveInPast") }); // MSG-A26-03
  } else if (latest && new Date(iso) <= new Date(latest.effectiveAt)) {
    issues.push({
      field: "effectiveAt",
      message: legalMsg("effectiveBeforeLatest", {
        x: latest.versionLabel,
        "thời điểm": formatVnDateTime(latest.effectiveAt),
      }),
    });
  }
  return issues;
}

/**
 * Trang soạn phiên bản mới của Điều khoản / Chính sách (ADM-26 luồng chính bước 2–3): trình soạn
 * thảo có định dạng chiếm phần lớn trang, cột phải là thiết lập phát hành (hiệu lực, bắt đồng ý
 * lại, tóm tắt thay đổi, số phiên bản sẽ đăng). Thanh nút dính trên cùng: Xem trước (AC-02), Lưu
 * nháp, Đăng phiên bản (AC-01). `draftId` không có thì là bản mới (lưu lần đầu tạo bản nháp).
 */
export function LegalDraftEditor({ type, draftId }: { type: LegalDocumentType; draftId?: number }) {
  const router = useRouter();
  const document = legalDocumentByType(type);
  const query = useQuery({
    queryKey: legalQueryKey(type),
    queryFn: () => unwrap(api.GET("/admin/legal-documents/{type}", { params: { path: { type } } })),
    // Đang soạn: không tự tải lại làm đổi giá trị gốc của biểu mẫu
    refetchOnWindowFocus: false,
  });
  const overview = query.data;
  const draft = draftId === undefined ? undefined : overview?.drafts.find((d) => d.id === draftId);

  if (query.isPending) {
    return (
      <div className={styles.editorPage} aria-busy>
        <Skeleton width={260} height={28} />
        <div className={styles.editorGrid}>
          <Skeleton height={520} />
          <Skeleton height={360} />
        </div>
      </div>
    );
  }
  if (query.error || !overview) {
    const message =
      query.error instanceof ApiError && query.error.displayMessage
        ? query.error.displayMessage
        : requireMsg(COMMON_MSG.serverBusy).body;
    return (
      <Banner
        tone="danger"
        action={
          <Button variant="secondary" onClick={() => query.refetch()}>
            Thử lại
          </Button>
        }
      >
        {message}
      </Banner>
    );
  }
  if (draftId !== undefined && !draft) {
    return (
      <EmptyState
        icon="search"
        title="Không tìm thấy bản nháp"
        description="Bản nháp đã được đăng hoặc đã bị xóa."
        action={
          <Button variant="secondary" onClick={() => router.push(legalPaths.list(document.slug))}>
            Về danh sách
          </Button>
        }
      />
    );
  }
  return <EditorForm key={draftId ?? "new"} type={type} overview={overview} draft={draft} />;
}

function EditorForm({
  type,
  overview,
  draft,
}: {
  type: LegalDocumentType;
  overview: LegalDocumentOverview;
  draft: LegalDocumentDraft | undefined;
}) {
  const router = useRouter();
  const queryClient = useQueryClient();
  const document = legalDocumentByType(type);
  const latest = overview.versions[0];
  const [draftId, setDraftId] = useState<number | undefined>(draft?.id);
  const [savedAt, setSavedAt] = useState<string | undefined>(draft?.updatedAt);
  const [confirming, setConfirming] = useState<Values | null>(null);
  const [leaving, setLeaving] = useState(false);
  const [previewing, setPreviewing] = useState(false);

  const defaultValues = useMemo<Values>(
    () =>
      draft
        ? {
            content: draft.content,
            changeSummary: draft.changeSummary ?? "",
            effectiveAt: draft.effectiveAt ? toVnLocal(draft.effectiveAt) : "",
            requireReconsent: draft.requireReconsent,
          }
        : {
            // Bắt đầu từ nội dung bản mới nhất để sửa tiếp (A1 sửa lỗi chính tả)
            content: latest ? toEditorHtml(latest.content, latest.contentFormat) : "",
            changeSummary: "",
            effectiveAt: suggestEffectiveAt(new Date(), latest?.effectiveAt),
            requireReconsent: true,
          },
    [draft, latest],
  );
  const form = useForm<Values>({ defaultValues });
  const errors = form.formState.errors;
  const isDirty = form.formState.isDirty;
  const [changeSummary, effectiveAt, requireReconsent, content] = useWatch({
    control: form.control,
    name: ["changeSummary", "effectiveAt", "requireReconsent", "content"],
  });
  const versionLabel = requireReconsent ? overview.nextVersionReconsent : overview.nextVersionMinor;
  const summaryLength = changeSummary.trim().length;
  const invalidate = () => queryClient.invalidateQueries({ queryKey: legalQueryKey(type) });

  // Rời trang (đóng tab, tải lại) khi còn thay đổi chưa lưu: trình duyệt hỏi lại
  useEffect(() => {
    if (!isDirty) return;
    const warn = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, [isDirty]);

  const toBody = (v: Values) => ({
    content: v.content,
    changeSummary: v.changeSummary.trim() || null,
    effectiveAt: vnLocalToIso(v.effectiveAt) ?? null,
    requireReconsent: v.requireReconsent,
  });

  const onApiError = (error: unknown) =>
    applyApiErrorToForm(error, form.setError, {
      fields: FIELDS,
      codeToField: {
        [LEGAL_MSG.contentRequired]: "changeSummary",
        [LEGAL_MSG.effectiveInPast]: "effectiveAt",
        [LEGAL_MSG.effectiveBeforeLatest]: "effectiveAt",
      },
    });

  const save = useMutation({
    mutationFn: (v: Values) =>
      draftId === undefined
        ? unwrap(
            api.POST("/admin/legal-documents/{type}/drafts", {
              params: { path: { type } },
              body: toBody(v),
            }),
          )
        : unwrap(
            api.PUT("/admin/legal-documents/{type}/drafts/{draftId}", {
              params: { path: { type, draftId } },
              body: toBody(v),
            }),
          ),
    onSuccess: (saved, v) => {
      // Giá trị vừa lưu thành giá trị gốc: hết "có thay đổi chưa lưu"
      form.reset(v, { keepErrors: true });
      setSavedAt(saved.updatedAt);
      if (draftId === undefined) {
        setDraftId(saved.id);
        // Đổi địa chỉ sang bản nháp vừa tạo, không tải lại trang (giữ lịch sử hoàn tác)
        window.history.replaceState(null, "", legalPaths.draft(document.slug, saved.id));
      }
      toast({ tone: "success", title: legalMsg("draftSaved") }); // MSG-A26-09
      void invalidate();
    },
    onError: onApiError,
  });

  const publish = useMutation({
    mutationFn: (v: Values) =>
      unwrap(
        api.POST("/admin/legal-documents/{type}/versions", {
          params: { path: { type } },
          body: { ...toBody(v), effectiveAt: vnLocalToIso(v.effectiveAt) ?? "", draftId },
        }),
      ),
    onSuccess: (version, v) => {
      setConfirming(null);
      form.reset(v);
      toast({
        tone: "success",
        // MSG-A26-05
        title: legalMsg("published", {
          x: version.versionLabel,
          "thời điểm": formatVnDateTime(version.effectiveAt),
        }),
      });
      void invalidate();
      router.push(legalPaths.list(document.slug));
    },
    onError: (error) => {
      setConfirming(null);
      onApiError(error);
    },
  });

  const busy = save.isPending || publish.isPending;

  const onSave = useCallback(() => {
    if (busy) return;
    const v = form.getValues();
    form.clearErrors();
    // Bản nháp lưu dở được; chỉ chặn tóm tắt quá độ dài (V-01)
    if (v.changeSummary.trim().length > SUMMARY_MAX) {
      form.setError("changeSummary", { message: legalMsg("contentRequired") });
      return;
    }
    save.mutate(v);
  }, [busy, form, save]);

  // AC-01: hợp lệ thì hỏi lại bằng MSG-A26-01
  const onPublish = () => {
    const v = form.getValues();
    form.clearErrors();
    const issues = publishIssues(v, overview);
    issues.forEach((i, index) =>
      form.setError(i.field, { message: i.message }, { shouldFocus: index === 0 }),
    );
    if (issues.length === 0) setConfirming(v);
  };

  // Ctrl+S / Cmd+S: lưu nháp
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "s") {
        e.preventDefault();
        onSave();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onSave]);

  const back = () => {
    if (isDirty) setLeaving(true);
    else router.push(legalPaths.list(document.slug));
  };

  const confirmMsg =
    confirming &&
    confirmPublishMsg({
      version: versionLabel,
      effectiveAt: formatVnDateTime(vnLocalToIso(confirming.effectiveAt) ?? new Date()),
      requireReconsent: confirming.requireReconsent,
      userCount: formatNumber(overview.reconsentUserCount),
    });
  const leaveMsg = legalConfirm("confirmLeave");

  const saveStatus = save.isPending
    ? "Đang lưu…"
    : isDirty
      ? "Có thay đổi chưa lưu"
      : savedAt
        ? `Đã lưu lúc ${formatVnDateTime(savedAt)}`
        : "Chưa lưu";

  return (
    <div className={styles.editorPage}>
      <header className={styles.editorHeader} style={{ minHeight: HEADER_HEIGHT }}>
        <Button
          variant="ghost"
          iconOnly
          icon="arrow-left"
          aria-label="Về danh sách"
          onClick={back}
        />
        <div className={styles.editorTitle}>
          <h1>{draftId === undefined ? "Phiên bản mới" : "Bản nháp"}</h1>
          <p>
            {document.label}
            <span aria-hidden> · </span>
            <span className={isDirty ? styles.unsaved : undefined} role="status" aria-live="polite">
              {saveStatus}
            </span>
          </p>
        </div>
        <div className={styles.editorActions}>
          {/* AC-02 */}
          <Button variant="ghost" icon="eye" onClick={() => setPreviewing(true)}>
            Xem trước
          </Button>
          <Button variant="secondary" onClick={onSave} loading={save.isPending} disabled={busy}>
            Lưu nháp
          </Button>
          <Button onClick={onPublish} loading={publish.isPending} disabled={busy}>
            Đăng phiên bản
          </Button>
        </div>
      </header>

      <FormRootError errors={errors} />

      <div className={styles.editorGrid}>
        <div className={styles.editorMain}>
          <Controller
            control={form.control}
            name="content"
            render={({ field }) => (
              <RichTextEditor
                label="Nội dung"
                required
                value={field.value}
                onChange={field.onChange}
                // HTML trình soạn thảo chuẩn hóa = giá trị gốc (chưa sửa thì không báo thay đổi)
                onReady={(html) =>
                  form.resetField("content", { defaultValue: html, keepError: true })
                }
                error={errors.content?.message}
                placeholder="Nhập nội dung văn bản…"
                toolbarStickyTop={HEADER_HEIGHT}
              />
            )}
          />
        </div>

        <aside className={styles.editorAside}>
          <Card title="Phát hành">
            <div className={styles.form}>
              <div className={styles.versionBadge}>
                <span>Sẽ đăng là phiên bản</span>
                <strong>{versionLabel}</strong>
                <small>
                  {requireReconsent
                    ? "Tăng số chính: người dùng được hỏi đồng ý lại khi mở app."
                    : "Tăng số phụ: sửa nhỏ, người dùng không bị hỏi lại."}
                </small>
              </div>
              <Input
                label="Hiệu lực từ (giờ Việt Nam)"
                type="datetime-local"
                required
                hint={
                  latest
                    ? `Sau hiệu lực của phiên bản ${latest.versionLabel} (${formatVnDateTime(latest.effectiveAt)}).`
                    : "Ở tương lai."
                }
                error={errors.effectiveAt?.message}
                {...form.register("effectiveAt")}
              />
              <Controller
                control={form.control}
                name="requireReconsent"
                render={({ field }) => (
                  <Checkbox
                    checked={field.value}
                    onCheckedChange={(v) => {
                      field.onChange(v === true);
                      // Đổi ô này thì điều kiện tóm tắt (V-01) đổi theo
                      if (errors.changeSummary) form.clearErrors("changeSummary");
                    }}
                    label="Bắt người dùng đồng ý lại"
                  />
                )}
              />
              <div>
                <Textarea
                  label="Tóm tắt thay đổi"
                  required={requireReconsent}
                  rows={4}
                  hint={`Hiện trong bảng đồng ý trên app. ${SUMMARY_MIN}–${SUMMARY_MAX} ký tự khi bắt đồng ý lại.`}
                  error={errors.changeSummary?.message}
                  {...form.register("changeSummary")}
                />
                <span
                  className={[
                    styles.counter,
                    summaryLength > SUMMARY_MAX ? styles.counterOver : "",
                  ].join(" ")}
                  aria-live="polite"
                >
                  {summaryLength}/{SUMMARY_MAX}
                </span>
              </div>
            </div>
          </Card>
          <p className={styles.asideNote}>
            <Icon name="lock" size={16} />
            Phiên bản đã đăng không sửa được. Trước giờ hiệu lực vẫn hủy lịch được, nội dung chuyển
            về bản nháp.
          </p>
        </aside>
      </div>

      {previewing && (
        <LegalPreviewDialog
          preview={{
            documentLabel: document.label,
            versionLabel,
            effectiveAt: vnLocalToIso(effectiveAt),
            content,
            changeSummary: changeSummary.trim(),
            requireReconsent,
          }}
          onClose={() => setPreviewing(false)}
        />
      )}

      {confirmMsg && (
        <ConfirmDialog
          open
          onOpenChange={(open) => !open && !publish.isPending && setConfirming(null)}
          title={confirmMsg.title}
          description={confirmMsg.body}
          cancelLabel={confirmMsg.buttons[0] ?? "Hủy"}
          confirmLabel={confirmMsg.buttons[1] ?? "Đăng"}
          loading={publish.isPending}
          onConfirm={() => publish.mutate(confirming!)}
        />
      )}

      {leaving && (
        // MSG-A26-12
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && setLeaving(false)}
          title={leaveMsg.title}
          description={leaveMsg.body}
          cancelLabel={leaveMsg.cancel}
          confirmLabel={leaveMsg.confirm}
          onConfirm={() => {
            setLeaving(false);
            router.push(legalPaths.list(document.slug));
          }}
        />
      )}
    </div>
  );
}
