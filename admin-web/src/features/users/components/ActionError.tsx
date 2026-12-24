import { Banner, Button } from "@/components/ui";
import { errorMessageOf, NetworkError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";

/** Lỗi khi gửi thao tác, hiện trong hộp thoại; mất mạng thì có nút Thử lại (MSG-A16-04, MSG-A17-01). */
export function ActionError({
  error,
  onRetry,
  code = "MSG-A16-04",
}: {
  error: unknown;
  onRetry: () => void;
  code?: "MSG-A16-04" | "MSG-A17-01";
}) {
  if (!error) return null;
  if (!(error instanceof NetworkError)) {
    return <Banner tone="danger">{errorMessageOf(error)}</Banner>;
  }
  const msg = requireMsg(code);
  return (
    <Banner
      tone="danger"
      title={msg.title}
      action={
        <Button variant="secondary" onClick={onRetry}>
          {msg.buttons}
        </Button>
      }
    >
      {msg.body}
    </Banner>
  );
}
