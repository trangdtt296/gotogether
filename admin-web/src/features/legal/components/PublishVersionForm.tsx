"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useMemo, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { Button, Checkbox, ConfirmDialog, Dialog, Input, Textarea, toast } from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { formatNumber } from "@/lib/format";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import {
  formatVnDateTime,
  suggestEffectiveAt,
  vnLocalToIso,
} from "@/features/legal/effective-time";
import { confirmPublishMsg, LEGAL_MSG, legalMsg } from "@/features/legal/messages";
import type {
  LegalDocumentOverview,
  LegalDocumentType,
  LegalDocumentVersion,
} from "@/features/legal/types";
import { LegalPreviewDialog } from "./LegalPreviewDialog";
import styles from "./legal.module.css";

/** V-01: tóm tắt ≤ 300 ký tự, 10–300 khi bắt đồng ý lại (máy chủ kiểm tra lại). */
const SUMMARY_MIN = 10;
const SUMMARY_MAX = 300;

const FORM_ID = "publish-legal-version-form";

const FIELDS = ["content", "changeSummary", "effectiveAt", "requireReconsent"] as const;

function buildSchema(latest: LegalDocumentVersion | undefined) {
  return z
    .object({
      content: z.string(),
      changeSummary: z.string(),
      effectiveAt: z.string(),
      requireReconsent: z.boolean(),
    })
    .superRefine((v, ctx) => {
      const required = legalMsg("contentRequired"); // MSG-A26-02
      if (v.content.trim() === "") {
        ctx.addIssue({ code: "custom", path: ["content"], message: required });
      }
      const summary = v.changeSummary.trim().length;
      if (summary > SUMMARY_MAX || (v.requireReconsent && summary < SUMMARY_MIN)) {
        ctx.addIssue({ code: "custom", path: ["changeSummary"], message: required });
      }
      // V-02: ở tương lai (MSG-A26-03) và sau hiệu lực của phiên bản mới nhất (MSG-A26-04)
      const iso = vnLocalToIso(v.effectiveAt);
      if (!iso || new Date(iso) <= new Date()) {
        ctx.addIssue({
          code: "custom",
          path: ["effectiveAt"],
          message: legalMsg("effectiveInPast"),
        });
      } else if (latest && new Date(iso) <= new Date(latest.effectiveAt)) {
        ctx.addIssue({
          code: "custom",
          path: ["effectiveAt"],
          message: legalMsg("effectiveBeforeLatest", {
            x: latest.versionLabel,
            "thời điểm": formatVnDateTime(latest.effectiveAt),
          }),
        });
      }
    });
}
type Values = z.infer<ReturnType<typeof buildSchema>>;

/**
 * Hộp thoại biểu mẫu phiên bản mới (STT 3, ADM-26 luồng chính bước 2–3): nội dung, tóm tắt thay đổi, ngày giờ
 * hiệu lực, ô "Bắt đồng ý lại". Số phiên bản do máy chủ cấp: bắt đồng ý lại thì tăng số chính, không
 * thì tăng số phụ (A1).
 */
export function PublishVersionForm({
  type,
  documentLabel,
  overview,
  onCancel,
  onPublished,
}: {
  type: LegalDocumentType;
  documentLabel: string;
  overview: LegalDocumentOverview;
  onCancel: () => void;
  onPublished: (version: LegalDocumentVersion) => void;
}) {
  const latest = overview.versions[0];
  const schema = useMemo(() => buildSchema(latest), [latest]);
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: {
      // Bắt đầu từ nội dung bản mới nhất để sửa tiếp (A1 sửa lỗi chính tả)
      content: latest?.content ?? "",
      changeSummary: "",
      effectiveAt: suggestEffectiveAt(new Date(), latest?.effectiveAt),
      requireReconsent: true,
    },
  });
  const [confirming, setConfirming] = useState<Values | null>(null);
  const [previewing, setPreviewing] = useState(false);

  const [content, changeSummary, effectiveAt, requireReconsent] = useWatch({
    control: form.control,
    name: ["content", "changeSummary", "effectiveAt", "requireReconsent"],
  });
  const versionLabel = requireReconsent ? overview.nextVersionReconsent : overview.nextVersionMinor;
  const summaryLength = changeSummary.trim().length;
  const errors = form.formState.errors;

  const publish = useMutation({
    mutationFn: (v: Values) =>
      unwrap(
        api.POST("/admin/legal-documents/{type}/versions", {
          params: { path: { type } },
          body: {
            content: v.content,
            changeSummary: v.changeSummary.trim() || null,
            effectiveAt: vnLocalToIso(v.effectiveAt) ?? "",
            requireReconsent: v.requireReconsent,
          },
        }),
      ),
    onSuccess: (version) => {
      setConfirming(null);
      toast({
        tone: "success",
        // MSG-A26-05
        title: legalMsg("published", {
          x: version.versionLabel,
          "thời điểm": formatVnDateTime(version.effectiveAt),
        }),
      });
      onPublished(version);
    },
    onError: (error) => {
      setConfirming(null);
      applyApiErrorToForm(error, form.setError, {
        fields: FIELDS,
        codeToField: {
          [LEGAL_MSG.contentRequired]: "changeSummary",
          [LEGAL_MSG.effectiveInPast]: "effectiveAt",
          [LEGAL_MSG.effectiveBeforeLatest]: "effectiveAt",
        },
      });
    },
  });

  const confirmMsg =
    confirming &&
    confirmPublishMsg({
      version: versionLabel,
      effectiveAt: formatVnDateTime(vnLocalToIso(confirming.effectiveAt) ?? new Date()),
      requireReconsent: confirming.requireReconsent,
      userCount: formatNumber(overview.reconsentUserCount),
    });

  return (
    <Dialog
      open
      size="lg"
      // Không đóng khi bấm ra ngoài / Esc: tránh mất nội dung đang soạn
      dismissible={false}
      onOpenChange={(open) => !open && !publish.isPending && onCancel()}
      title={`Phiên bản mới – ${documentLabel}`}
      actions={
        <>
          <Button variant="ghost" onClick={onCancel} disabled={publish.isPending}>
            Hủy
          </Button>
          {/* AC-02 */}
          <Button variant="secondary" icon="eye" onClick={() => setPreviewing(true)}>
            Xem trước
          </Button>
          <Button type="submit" form={FORM_ID} loading={publish.isPending}>
            Đăng phiên bản
          </Button>
        </>
      }
    >
      <form
        id={FORM_ID}
        className={styles.form}
        noValidate
        // AC-01: hợp lệ thì hỏi lại bằng MSG-A26-01
        onSubmit={form.handleSubmit((v) => setConfirming(v))}
      >
        <FormRootError errors={errors} />
        <Textarea
          label="Nội dung"
          required
          className={styles.contentInput}
          hint="Văn bản thường; mỗi đoạn cách nhau bằng một dòng trống."
          error={errors.content?.message}
          {...form.register("content")}
        />
        <Textarea
          label="Tóm tắt thay đổi"
          required={requireReconsent}
          rows={2}
          hint={`Hiện trong bảng đồng ý trên app. ${SUMMARY_MIN}–${SUMMARY_MAX} ký tự khi bắt đồng ý lại.`}
          error={errors.changeSummary?.message}
          {...form.register("changeSummary")}
        />
        <span
          className={[styles.counter, summaryLength > SUMMARY_MAX ? styles.counterOver : ""].join(
            " ",
          )}
          aria-live="polite"
        >
          {summaryLength}/{SUMMARY_MAX}
        </span>
        <div className={styles.row2}>
          <Input
            label="Hiệu lực từ (giờ Việt Nam)"
            type="datetime-local"
            required
            error={errors.effectiveAt?.message}
            {...form.register("effectiveAt")}
          />
          <div className={styles.checkboxCell}>
            <Controller
              control={form.control}
              name="requireReconsent"
              render={({ field }) => (
                <Checkbox
                  checked={field.value}
                  onCheckedChange={(v) => {
                    field.onChange(v);
                    // Đổi ô này thì điều kiện tóm tắt (V-01) đổi theo
                    if (form.formState.isSubmitted) void form.trigger("changeSummary");
                  }}
                  label="Bắt người dùng đồng ý lại"
                />
              )}
            />
          </div>
        </div>
        <div className={styles.versionHint}>
          Sẽ đăng là phiên bản <strong>{versionLabel}</strong>
          {requireReconsent
            ? "· người dùng được hỏi đồng ý lại khi mở app."
            : "· sửa nhỏ, người dùng không bị hỏi lại."}
        </div>
      </form>

      {previewing && (
        <LegalPreviewDialog
          preview={{
            documentLabel,
            versionLabel,
            effectiveAt: vnLocalToIso(effectiveAt),
            content,
            changeSummary: changeSummary.trim(),
            requireReconsent: requireReconsent,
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
    </Dialog>
  );
}
