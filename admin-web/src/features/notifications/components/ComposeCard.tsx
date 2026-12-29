"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { z } from "zod";
import { UnsavedChangesGuard } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { FormRootError } from "@/components/form";
import { Button, Card, Input, Select, Textarea, toast } from "@/components/ui";
import { cityQueryKeys } from "@/features/cities/types";
import {
  audienceLabel,
  AUDIENCES,
  BODY_MAX,
  CATEGORIES,
  count,
  historyKey,
  TARGETS,
  TITLE_MAX,
  type ManualPushPreview,
  type ManualPushRequest,
} from "@/features/notifications/types";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { fillMsgParams, requireMsg } from "@/lib/messages";
import { PushPreview } from "./PushPreview";
import { SendDialog } from "./SendDialog";
import styles from "./notifications.module.css";

// V-01
const LENGTH_ERROR = requireMsg("MSG-A21-02").body;

const schema = z
  .object({
    audience: z.enum(["ALL", "CITY", "GROUP_MEMBERS", "NO_GROUP"]),
    cityId: z.string(),
    category: z.enum(["NEW_MISSION", "GROUP_ACTIVITY", "PROPOSAL_BADGE_VOUCHER"]),
    title: z.string().trim().min(1, "Nhập tiêu đề.").max(TITLE_MAX, LENGTH_ERROR),
    body: z.string().trim().min(1, "Nhập nội dung.").max(BODY_MAX, LENGTH_ERROR),
    target: z.enum(["HOME", "GROUPS", "PASSPORT", "LEADERBOARD", "COLLECTION", "PROPOSALS"]),
  })
  .refine((v) => v.audience !== "CITY" || v.cityId, {
    path: ["cityId"],
    message: "Chọn thành phố.",
  });
type Values = z.infer<typeof schema>;

const EMPTY: Values = {
  audience: "ALL",
  cityId: "",
  category: "NEW_MISSION",
  title: "",
  body: "",
  target: "HOME",
};

interface Pending {
  request: ManualPushRequest;
  preview: ManualPushPreview;
}

/** STT 2, AC-01: soạn, đếm người nhận, xác nhận MSG-A21-01 rồi gửi ngay. */
export function ComposeCard() {
  const client = useQueryClient();
  const [pending, setPending] = useState<Pending | null>(null);
  const form = useForm<Values>({ resolver: zodResolver(schema), defaultValues: EMPTY });
  const { errors, isDirty } = form.formState;
  const [audience, title, body] = useWatch({
    control: form.control,
    name: ["audience", "title", "body"],
  });
  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });

  const onError = (error: unknown) => {
    setPending(null);
    // V-02: MSG-A21-03 hiện ở đầu biểu mẫu
    applyApiErrorToForm(error, form.setError, { fields: ["title", "body"] });
  };
  const preview = useMutation({
    mutationFn: async (request: ManualPushRequest): Promise<Pending> => ({
      request,
      preview: await unwrap(api.POST("/admin/notifications/preview", { body: request })),
    }),
    onSuccess: setPending,
    onError,
  });
  const send = useMutation({
    mutationFn: ({ request }: Pending) =>
      unwrap(api.POST("/admin/notifications", { body: request })),
    onSuccess: (_, sent) => {
      toast({
        tone: "success",
        title: fillMsgParams(requireMsg("MSG-A21-04").body, {
          n: count(sent.preview.recipientCount),
        }),
      });
      setPending(null);
      form.reset(EMPTY);
      client.invalidateQueries({ queryKey: historyKey });
    },
    onError,
  });

  const submit = form.handleSubmit(({ cityId, ...v }) =>
    preview.mutate({
      ...v,
      cityId: v.audience === "CITY" ? Number(cityId) : null,
      // Mỗi lần soạn một mã: bấm lại khi mạng chập chờn không gửi trùng
      clientRequestId: crypto.randomUUID(),
    }),
  );

  return (
    <Card title="Soạn thông báo">
      <UnsavedChangesGuard dirty={isDirty} />
      <div className={styles.compose}>
        <form className={styles.stack} noValidate onSubmit={submit}>
          <FormRootError errors={errors} />
          <div className={styles.pair}>
            <Controller
              control={form.control}
              name="audience"
              render={({ field }) => (
                <Select
                  id="audience"
                  label="Đối tượng"
                  required
                  options={AUDIENCES}
                  value={field.value}
                  onValueChange={field.onChange}
                />
              )}
            />
            {audience === "CITY" && (
              <Controller
                control={form.control}
                name="cityId"
                render={({ field }) => (
                  <Select
                    id="cityId"
                    ref={field.ref}
                    label="Thành phố"
                    required
                    placeholder="Chọn thành phố"
                    options={(cities.data ?? []).map((c) => ({
                      value: String(c.id),
                      label: c.name,
                    }))}
                    error={errors.cityId?.message}
                    value={field.value}
                    onValueChange={field.onChange}
                  />
                )}
              />
            )}
          </div>
          <Input
            label="Tiêu đề"
            required
            autoComplete="off"
            hint={`${title.trim().length}/${TITLE_MAX} ký tự`}
            error={errors.title?.message}
            {...form.register("title")}
          />
          <Textarea
            label="Nội dung"
            required
            rows={3}
            hint={`${body.trim().length}/${BODY_MAX} ký tự`}
            error={errors.body?.message}
            {...form.register("body")}
          />
          <div className={styles.pair}>
            <Controller
              control={form.control}
              name="category"
              render={({ field }) => (
                <Select
                  id="category"
                  label="Loại thông báo"
                  required
                  hint="Người tắt loại này chỉ thấy trong hộp thông báo."
                  options={CATEGORIES}
                  value={field.value}
                  onValueChange={field.onChange}
                />
              )}
            />
            <Controller
              control={form.control}
              name="target"
              render={({ field }) => (
                <Select
                  id="target"
                  label="Màn hình đích"
                  required
                  hint="Màn mở ra khi người chơi bấm thông báo."
                  options={TARGETS}
                  value={field.value}
                  onValueChange={field.onChange}
                />
              )}
            />
          </div>
          <div className={styles.actions}>
            <p className={styles.note}>Gửi ngay, không hẹn giờ. Không gửi từ 22:00 tới 07:00.</p>
            <Button type="submit" loading={preview.isPending}>
              Gửi
            </Button>
          </div>
        </form>
        <PushPreview title={title} body={body} />
      </div>
      {pending && (
        <SendDialog
          request={pending.request}
          audience={audienceLabel({
            audience: pending.request.audience,
            cityName: cities.data?.find((c) => c.id === pending.request.cityId)?.name,
          })}
          preview={pending.preview}
          loading={send.isPending}
          onCancel={() => setPending(null)}
          onConfirm={() => send.mutate(pending)}
        />
      )}
    </Card>
  );
}
