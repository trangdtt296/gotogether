import { Banner, Button } from "@/components/ui";
import { errorMessageOf, NetworkError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";

/** Lỗi khi gửi thao tác, hiện trong hộp thoại; mất mạng thì có nút Thử lại (E2, MSG-A16-04). */
export function ActionError({ error, onRetry }: { error: unknown; onRetry: () => void }) {
  if (!error) return null;
  if (!(error instanceof NetworkError)) {
    return <Banner tone="danger">{errorMessageOf(error)}</Banner>;
  }
  const msg = requireMsg("MSG-A16-04");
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
