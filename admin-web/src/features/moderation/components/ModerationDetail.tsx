/* eslint-disable @next/next/no-img-element -- ảnh riêng tư đọc qua BFF kèm phiên admin, next/image không tải được */
"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import Link from "next/link";
import { useEffect, useState } from "react";
import {
  Badge,
  Banner,
  Button,
  Card,
  ConfirmDialog,
  Dialog,
  RadioGroup,
  Skeleton,
  Textarea,
  toast,
} from "@/components/ui";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { DIFFICULTY_LABEL } from "@/features/missions/types";
import {
  ACTION_LABEL,
  categoryLabel,
  moderationQueryKeys,
  STATUS,
  type Action,
  type ModerationItem,
} from "@/features/moderation/labels";
import { isReasonValid } from "@/features/users/labels";
import { api, unwrap } from "@/lib/api/client";
import { API_PROXY_PATH } from "@/lib/env";
import { ApiError, errorMessageOf, NetworkError } from "@/lib/http";
import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";
import { CompletionPicker } from "./CompletionPicker";
import styles from "./moderation.module.css";

/** Báo "còn đang mở" để giữ mục; máy chủ tự bỏ sau 2 phút không báo (E1). */
const HEARTBEAT_MS = 30_000;
const NOTE_MAX = 500;
const REPLY_MIN = 10;
const REPLY_MAX = 1000;

const lengthOf = (text: string) => [...text.trim()].length;

/** ADM-15 luồng chính 2–4: nội dung báo cáo, lượt bị báo cáo và phần xử lý. */
export function ModerationDetail({ id, onMoved }: { id: number; onMoved: () => void }) {
  const queryClient = useQueryClient();
  const [action, setAction] = useState<Action | "">("");
  // null: chưa sửa, hiện ghi chú đã lưu (lần tải lại định kỳ không ghi đè chữ đang gõ)
  const [noteDraft, setNoteDraft] = useState<string | null>(null);
  const [reply, setReply] = useState("");
  const [replyError, setReplyError] = useState<string>();
  const [noteError, setNoteError] = useState<string>();
  const [picking, setPicking] = useState(false);
  const [confirming, setConfirming] = useState(false);
  const [holderSeen, setHolderSeen] = useState(false);
  const params = { path: { itemId: id } };

  const query = useQuery({
    queryKey: moderationQueryKeys.item(id),
    queryFn: () => unwrap(api.POST("/admin/moderation/items/{itemId}/review", { params })),
    refetchInterval: HEARTBEAT_MS,
    staleTime: 0,
    gcTime: 0,
  });

  // Rời mục thì cho người khác xử lý; lỗi thì thôi, máy chủ tự hết hạn
  useEffect(
    () => () => {
      void api
        .DELETE("/admin/moderation/items/{itemId}/review", { params: { path: { itemId: id } } })
        .catch(() => {});
    },
    [id],
  );

  // BR-01: mở mục là Mới thành Đang xử lý, danh sách bên trái đổi theo
  const status = query.data?.status;
  useEffect(() => {
    if (status) void queryClient.invalidateQueries({ queryKey: moderationQueryKeys.lists });
  }, [status, queryClient]);

  const change = useMutation({
    mutationFn: (run: () => Promise<ModerationItem>) => run(),
    onSuccess: (item) => {
      queryClient.setQueryData(moderationQueryKeys.item(id), item);
      void queryClient.invalidateQueries({ queryKey: moderationQueryKeys.lists });
      void queryClient.invalidateQueries({ queryKey: moderationQueryKeys.counts });
    },
    onError: (error) => {
      setConfirming(false);
      if (!(error instanceof ApiError)) return;
      if (error.code === "MSG-A15-04") setReplyError(error.displayMessage);
      if (error.code === "MSG-A16-05") setNoteError(error.displayMessage);
      if (error.code === "MSG-A15-02") setHolderSeen(false);
      // Mục hoặc lượt đã đổi ở nơi khác
      if (error.status === 409) void query.refetch();
    },
  });

  const item = query.data;
  if (!item) {
    return (
      <Card>
        {query.error ? (
          <Banner
            tone="danger"
            action={
              <Button variant="secondary" onClick={() => void query.refetch()}>
                Thử lại
              </Button>
            }
          >
            {errorMessageOf(query.error)}
          </Banner>
        ) : (
          <Skeleton height="320px" />
        )}
      </Card>
    );
  }

  const pending = item.status === "NEW" || item.status === "IN_PROGRESS";
  const locked = !pending || !!item.handlerName;
  const c = item.completion;
  const note = noteDraft ?? item.internalNote ?? "";
  const removal = item.queue === "PHOTO_REMOVAL";
  const replyRequired = removal && item.canReply;
  const base = `${API_PROXY_PATH}/admin/moderation/items/${id}`;

  const cancelBlocked = !c
    ? undefined
    : c.status === "CANCELLED"
      ? "Lượt này đã bị hủy."
      : c.seasonFinalized
        ? requireMsg("MSG-A15-05").body
        : undefined;
  const options = [
    {
      value: "HIDE_PHOTO",
      label: c?.photoHidden ? "Ẩn ảnh (ảnh đã ẩn)" : ACTION_LABEL.HIDE_PHOTO,
      disabled: locked || !c || c.photoHidden,
    },
    {
      value: "CANCEL_COMPLETION",
      label: ACTION_LABEL.CANCEL_COMPLETION,
      disabled: locked || !c || !!cancelBlocked,
    },
    // A3: khóa người gửi ảnh của lượt đang gắn
    {
      value: "LOCK_ACCOUNT",
      label: c ? `Khóa tài khoản người gửi ảnh (${c.submittedByName})` : ACTION_LABEL.LOCK_ACCOUNT,
      disabled: locked || c?.submittedByStatus !== "ACTIVE",
    },
    { value: "DISMISS", label: ACTION_LABEL.DISMISS, disabled: locked },
  ];

  const decide = () => {
    if (!action) return;
    change.mutate(async () => {
      const done = await unwrap(
        api.POST("/admin/moderation/items/{itemId}/decision", {
          params,
          body: { action, note: note.trim() || null, reply: reply.trim() || null },
        }),
      );
      setConfirming(false);
      toast({ tone: "success", title: "Đã xử lý báo cáo." });
      return done;
    });
  };

  const submit = () => {
    const length = lengthOf(reply);
    // V-01
    if ((length > 0 || replyRequired) && (length < REPLY_MIN || length > REPLY_MAX)) {
      setReplyError(requireMsg("MSG-A15-04").body);
      return;
    }
    // ADM-16 V-01: ghi chú là lý do khóa
    if (action === "LOCK_ACCOUNT" && !isReasonValid(note)) {
      setNoteError(requireMsg("MSG-A16-05").body);
      return;
    }
    if (action === "CANCEL_COMPLETION" || action === "LOCK_ACCOUNT") setConfirming(true);
    else decide();
  };

  const link = (completionId: number | null) => {
    setPicking(false);
    setAction("");
    change.mutate(() =>
      unwrap(
        api.PUT("/admin/moderation/items/{itemId}/completion", { params, body: { completionId } }),
      ),
    );
  };

  const saveNote = () =>
    change.mutate(async () => {
      const saved = await unwrap(
        api.PUT("/admin/moderation/items/{itemId}/note", {
          params,
          body: { note: note.trim() || null },
        }),
      );
      setNoteDraft(null);
      toast({ tone: "success", title: "Đã lưu ghi chú." });
      return saved;
    });

  const move = () =>
    change.mutate(async () => {
      const moved = await unwrap(
        api.POST("/admin/moderation/items/{itemId}/photo-removal", { params }),
      );
      toast({ tone: "success", title: "Đã chuyển sang Yêu cầu gỡ ảnh." });
      onMoved();
      return moved;
    });

  const device = [item.appVersion && `App ${item.appVersion}`, item.osVersion, item.deviceModel]
    .filter(Boolean)
    .join(" · ");
  const confirmMsg = requireMsg(action === "LOCK_ACCOUNT" ? "MSG-A16-01" : "MSG-A15-01");
  const [keep, confirmLabel] = msgButtons(confirmMsg);
  const network = requireMsg("MSG-A15-03");
  const plainError =
    change.error instanceof ApiError &&
    change.error.code !== "MSG-A15-02" &&
    change.error.code !== "MSG-A15-04" &&
    change.error.code !== "MSG-A16-05"
      ? change.error
      : null;

  return (
    <div className={styles.stack}>
      {/* E2 */}
      {change.error instanceof NetworkError && (
        <Banner
          tone="danger"
          title={network.title}
          action={
            <Button
              variant="secondary"
              onClick={() => change.variables && change.mutate(change.variables)}
            >
              {network.buttons}
            </Button>
          }
        >
          {network.body}
        </Banner>
      )}
      {plainError && <Banner tone="warning">{errorMessageOf(plainError)}</Banner>}
      {item.handlerName && (
        <Banner tone="warning">{item.handlerName} đang xử lý mục này. Bạn chỉ xem được.</Banner>
      )}

      <Card
        title={`${categoryLabel(item.category)} · ${item.reporterName ?? (item.category ? "Tài khoản đã xóa" : "Gửi từ trang web")}`}
        actions={<Badge tone={STATUS[item.status].tone}>{STATUS[item.status].label}</Badge>}
      >
        <div className={styles.stack}>
          <p className={styles.description}>{item.description}</p>
          {item.attachmentIds.length > 0 && (
            <div className={styles.attachments}>
              {item.attachmentIds.map((a, i) => (
                <a key={a} href={`${base}/attachments/${a}`} target="_blank" rel="noreferrer">
                  <img src={`${base}/attachments/${a}`} alt={`Ảnh đính kèm ${i + 1}`} />
                </a>
              ))}
            </div>
          )}
          <dl className={styles.details}>
            <dt>Gửi lúc</dt>
            <dd>{formatVnDateTime(item.sentAt)}</dd>
            {item.dueAt && (
              <>
                <dt>Hạn xử lý</dt>
                <dd>
                  {formatVnDateTime(item.dueAt)}
                  {item.overdue && <span className={styles.overdue}> Quá hạn</span>}
                </dd>
              </>
            )}
            {item.reporterCode && (
              <>
                <dt>Mã tài khoản</dt>
                <dd>{item.reporterCode}</dd>
              </>
            )}
            {/* ADM-24 A1: người gửi có thể không có tài khoản, trả lời qua email này */}
            {item.reporterEmail && (
              <>
                <dt>Email liên hệ</dt>
                <dd>{item.reporterEmail}</dd>
              </>
            )}
            {device && (
              <>
                <dt>Thiết bị</dt>
                <dd>{device}</dd>
              </>
            )}
          </dl>
          {/* A6 */}
          {!locked && !removal && item.category !== "SAFETY" && (
            <div>
              <Button size="sm" variant="secondary" onClick={move} disabled={change.isPending}>
                Chuyển sang Yêu cầu gỡ ảnh
              </Button>
            </div>
          )}
        </div>
      </Card>

      <Card
        title="Lượt hoàn thành bị báo cáo"
        actions={
          !locked && (
            <>
              {c && (
                <Button size="sm" variant="secondary" onClick={() => link(null)}>
                  Bỏ gắn
                </Button>
              )}
              <Button size="sm" variant="secondary" onClick={() => setPicking(true)}>
                {c ? "Đổi lượt" : "Chọn lượt"}
              </Button>
            </>
          )
        }
      >
        {c ? (
          <div className={styles.completion}>
            <a href={`${base}/completion-photo?c=${c.id}`} target="_blank" rel="noreferrer">
              {/* c trong địa chỉ: đổi lượt thì tải ảnh mới */}
              <img src={`${base}/completion-photo?c=${c.id}`} alt="Ảnh kép của lượt hoàn thành" />
            </a>
            <dl className={styles.details}>
              <dt>Nhiệm vụ</dt>
              <dd>
                {c.missionCode} {c.missionTitle}
              </dd>
              <dt>Nhóm</dt>
              <dd>
                {c.groupName} ({c.memberCount} người)
              </dd>
              <dt>Độ khó, điểm</dt>
              <dd>
                {DIFFICULTY_LABEL[c.difficulty]} · +{c.points}
              </dd>
              <dt>Người gửi ảnh</dt>
              <dd>
                <Link href={`/users?id=${c.submittedById}`}>{c.submittedByName}</Link>,{" "}
                {formatVnDateTime(c.completedAt)}
                {c.submittedByStatus === "LOCKED" && " (tài khoản đang bị khóa)"}
              </dd>
              <dt>Số khuôn mặt app đếm</dt>
              <dd>{c.faceCount}</dd>
              <dt>Mùa</dt>
              <dd>
                {c.cityName} · {c.seasonName}
                {c.seasonFinalized && " (đã chốt)"}
              </dd>
              <dt>Tình trạng</dt>
              <dd>
                {c.status === "CANCELLED" ? "Đã hủy" : "Hợp lệ"}
                {c.photoHidden && ", ảnh đã ẩn"}
              </dd>
            </dl>
          </div>
        ) : (
          <p className={styles.hint}>
            {pending
              ? "Báo cáo từ app không ghi sẵn lượt nào. Nếu báo cáo về ảnh kép, hãy chọn lượt để ẩn ảnh hoặc hủy lượt."
              : "Không gắn lượt hoàn thành nào."}
          </p>
        )}
        {c && (
          <div className={styles.history}>
            <h3>Vi phạm trước đây của nhóm và người gửi ảnh</h3>
            {item.history.length === 0 ? (
              <p className={styles.hint}>Chưa có.</p>
            ) : (
              <ul>
                {item.history.map((h) => (
                  <li key={`${h.occurredAt}-${h.action}`}>
                    {formatVnDateTime(h.occurredAt)}: {ACTION_LABEL[h.action]} · {h.missionTitle} (
                    {h.groupName})
                  </li>
                ))}
              </ul>
            )}
          </div>
        )}
      </Card>

      <Card title={pending ? "Xử lý" : "Kết quả"}>
        {pending ? (
          <div className={styles.stack}>
            <div>
              <p className={styles.label}>Hành động</p>
              <RadioGroup
                aria-label="Hành động"
                value={action}
                onValueChange={(v) => {
                  setAction(v as Action);
                  setNoteError(undefined);
                }}
                options={options}
              />
              {!c && !locked && (
                <p className={styles.hint}>
                  Chọn lượt hoàn thành để ẩn ảnh, hủy lượt hoặc khóa người gửi ảnh.
                </p>
              )}
              {cancelBlocked && <p className={styles.hint}>{cancelBlocked}</p>}
            </div>
            <Textarea
              name="note"
              label="Ghi chú nội bộ"
              rows={2}
              maxLength={NOTE_MAX}
              disabled={locked}
              required={action === "LOCK_ACCOUNT"}
              hint={
                action === "LOCK_ACCOUNT"
                  ? "Nhập lý do khóa, 10–300 ký tự. Người báo cáo không thấy."
                  : `${lengthOf(note)}/${NOTE_MAX} ký tự. Người báo cáo không thấy.`
              }
              error={noteError}
              value={note}
              onChange={(e) => {
                setNoteDraft(e.target.value);
                setNoteError(undefined);
              }}
            />
            {item.canReply && (
              <Textarea
                name="reply"
                label="Trả lời người báo cáo"
                required={replyRequired}
                rows={4}
                disabled={locked}
                hint={
                  replyRequired
                    ? "10–1.000 ký tự."
                    : "10–1.000 ký tự. Để trống thì báo cáo chuyển “Đã đóng”, người báo cáo không nhận thông báo."
                }
                error={replyError}
                value={reply}
                onChange={(e) => {
                  setReply(e.target.value);
                  setReplyError(undefined);
                }}
              />
            )}
            <div className={styles.buttons}>
              <Button
                variant="secondary"
                onClick={saveNote}
                disabled={locked || noteDraft === null || change.isPending}
              >
                Lưu ghi chú
              </Button>
              {/* AC-01 */}
              <Button onClick={submit} disabled={locked || !action} loading={change.isPending}>
                Xác nhận xử lý
              </Button>
            </div>
          </div>
        ) : (
          <dl className={styles.details}>
            <dt>Hành động</dt>
            <dd>{item.action ? ACTION_LABEL[item.action] : "—"}</dd>
            <dt>Người xử lý</dt>
            <dd>{item.handledByName ?? "—"}</dd>
            <dt>Ghi chú nội bộ</dt>
            <dd>{item.internalNote ?? "—"}</dd>
            <dt>Đã trả lời</dt>
            <dd>{item.responseText ?? "Không trả lời"}</dd>
          </dl>
        )}
      </Card>

      {picking && <CompletionPicker onClose={() => setPicking(false)} onPick={(x) => link(x.id)} />}

      {/* A1, A3 */}
      {c && (
        <ConfirmDialog
          open={confirming}
          onOpenChange={setConfirming}
          destructive
          title={fillMsgParams(confirmMsg.title, {
            "tên đăng nhập": c.submittedByUsername ?? c.submittedByName,
          })}
          description={fillMsgParams(confirmMsg.body, {
            "tên nhóm": c.groupName,
            x: c.points,
            n: c.stampCount,
          })}
          cancelLabel={keep}
          confirmLabel={confirmLabel ?? confirmMsg.title}
          loading={change.isPending}
          onConfirm={decide}
        />
      )}

      {/* E1 */}
      {item.handlerName && !holderSeen && (
        <Dialog
          open
          onOpenChange={() => setHolderSeen(true)}
          icon="warning"
          tone="warning"
          title={requireMsg("MSG-A15-02").title}
          description={fillMsgParams(requireMsg("MSG-A15-02").body, { Tên: item.handlerName })}
          actions={
            <Button onClick={() => setHolderSeen(true)}>{requireMsg("MSG-A15-02").buttons}</Button>
          }
        />
      )}
    </div>
  );
}
