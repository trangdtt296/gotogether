"use client";

import { CharacterCount, Placeholder } from "@tiptap/extensions";
import { EditorContent, useEditor, useEditorState, type Editor } from "@tiptap/react";
import StarterKit from "@tiptap/starter-kit";
import { Popover } from "radix-ui";
import { useEffect, useId, useRef, useState } from "react";
import { Button, Icon, Tooltip, type IconName, Dropdown } from "@/components/ui";
import { richTextClassName } from "@/components/ui/RichText/RichText";
import { formatNumber } from "@/lib/format";
import styles from "./RichTextEditor.module.css";

export interface RichTextEditorProps {
  label: string;
  /** HTML. Đổi từ ngoài (vd đặt lại biểu mẫu) thì trình soạn thảo cập nhật theo. */
  value: string;
  onChange: (html: string) => void;
  /**
   * Gọi 1 lần khi trình soạn thảo chuẩn hóa xong nội dung ban đầu (HTML có thể khác chút so với
   * `value`), để biểu mẫu lấy làm giá trị gốc và không báo "có thay đổi" khi chưa sửa gì.
   */
  onReady?: (html: string) => void;
  hint?: string;
  error?: string;
  required?: boolean;
  placeholder?: string;
  /** Chiều cao tối thiểu vùng soạn thảo (px). */
  minHeight?: number;
  /** Thanh công cụ dính cách mép trên bao nhiêu px (vd dưới thanh nút dính của trang). */
  toolbarStickyTop?: number;
  /**
   * Khung vừa tới đáy màn hình khi chưa cuộn trang (đã trừ tiêu đề, nhãn phía trên); nội dung dài
   * thì cuộn trong khung.
   */
  fillViewport?: boolean;
}

type BlockType = "paragraph" | "h2" | "h3";

/** Đường dẫn liên kết: http(s) / mailto; thiếu giao thức thì thêm https:// (máy chủ lọc lại). */
function normalizeHref(raw: string): string | null {
  const href = raw.trim();
  if (href === "") return null;
  if (/^(https?:|mailto:)/i.test(href)) return href;
  if (/^[\w.+-]+@[\w-]+\.[\w.-]+$/.test(href)) return `mailto:${href}`;
  return `https://${href}`;
}

/**
 * Trình soạn thảo có định dạng (design system · RichTextEditor): thanh công cụ dính trên cùng
 * (kiểu đoạn, đậm / nghiêng / gạch chân / gạch ngang, danh sách, trích dẫn, đường kẻ, liên kết,
 * hoàn tác), vùng soạn trông giống hệt lúc hiện (`RichText`), đếm số từ ở chân. Phím tắt chuẩn:
 * Ctrl+B / I / U, Ctrl+Z / Shift+Z. Trả HTML; máy chủ phải lọc lại trước khi lưu.
 */
export function RichTextEditor({
  label,
  value,
  onChange,
  onReady,
  hint,
  error,
  required,
  placeholder,
  minHeight = 420,
  toolbarStickyTop = 0,
  fillViewport = false,
}: RichTextEditorProps) {
  const id = useId();
  const noteId = `${id}-note`;
  const note = error ?? hint;
  const frameRef = useRef<HTMLDivElement>(null);

  // fillViewport: từ vị trí khung lúc chưa cuộn tới đáy màn hình (đã trừ tiêu đề, nhãn phía trên)
  useEffect(() => {
    const frame = frameRef.current;
    if (!fillViewport || !frame) return;
    const BOTTOM_GAP = 24;
    const fit = () => {
      frame.style.height = "";
      const top = frame.getBoundingClientRect().top + window.scrollY;
      frame.style.height = `${Math.max(320, window.innerHeight - top - BOTTOM_GAP)}px`;
    };
    fit();
    window.addEventListener("resize", fit);
    return () => window.removeEventListener("resize", fit);
  }, [fillViewport]);

  const editor = useEditor({
    // Next.js render ở máy chủ trước: tạo trình soạn thảo sau khi vào trình duyệt
    immediatelyRender: false,
    extensions: [
      StarterKit.configure({
        heading: { levels: [2, 3] },
        code: false,
        codeBlock: false,
        link: {
          openOnClick: false,
          autolink: true,
          defaultProtocol: "https",
          protocols: ["http", "https", "mailto"],
        },
      }),
      Placeholder.configure({ placeholder: placeholder ?? "" }),
      CharacterCount,
    ],
    content: value,
    editorProps: {
      attributes: {
        id,
        role: "textbox",
        "aria-multiline": "true",
        "aria-label": label,
        ...(note ? { "aria-describedby": noteId } : {}),
        ...(error ? { "aria-invalid": "true" } : {}),
        class: [richTextClassName, styles.content].join(" "),
        style: `min-height:${minHeight}px`,
      },
    },
    onCreate: ({ editor: e }) => onReady?.(e.getHTML()),
    onUpdate: ({ editor: e }) => onChange(e.isEmpty ? "" : e.getHTML()),
  });

  // Giá trị đổi từ ngoài (đặt lại biểu mẫu): nạp lại, không phát onUpdate
  useEffect(() => {
    if (!editor || editor.isDestroyed) return;
    const current = editor.isEmpty ? "" : editor.getHTML();
    if (value !== current) editor.commands.setContent(value, { emitUpdate: false });
  }, [editor, value]);

  return (
    <div className={styles.field}>
      <span className={styles.label} onClick={() => editor?.commands.focus()}>
        {label}
        {required && (
          <span className={styles.required} aria-hidden>
            *
          </span>
        )}
      </span>
      <div
        ref={frameRef}
        className={[
          styles.frame,
          fillViewport ? styles.fill : "",
          error ? styles.invalid : "",
        ].join(" ")}
        style={{ "--rte-sticky-top": `${toolbarStickyTop}px` } as React.CSSProperties}
      >
        {editor ? <Toolbar editor={editor} label={label} /> : <div className={styles.toolbar} />}
        <div className={styles.canvas}>
          {editor ? (
            <EditorContent editor={editor} />
          ) : (
            <div className={styles.content} style={{ minHeight }} aria-busy />
          )}
        </div>
        <Footer editor={editor} />
      </div>
      {note && (
        <span
          id={noteId}
          className={error ? styles.error : styles.hint}
          role={error ? "alert" : undefined}
        >
          {error && <Icon name="warning" size={16} />}
          {note}
        </span>
      )}
    </div>
  );
}

function Footer({ editor }: { editor: Editor | null }) {
  const words = useEditorState({
    editor,
    selector: ({ editor: e }) => (e ? e.storage.characterCount.words() : 0),
  });
  return (
    <div className={styles.footer} aria-live="polite">
      {formatNumber(words ?? 0)} từ
    </div>
  );
}

function Toolbar({ editor, label }: { editor: Editor; label: string }) {
  const state = useEditorState({
    editor,
    selector: ({ editor: e }) => ({
      block: (e.isActive("heading", { level: 2 })
        ? "h2"
        : e.isActive("heading", { level: 3 })
          ? "h3"
          : "paragraph") as BlockType,
      bold: e.isActive("bold"),
      italic: e.isActive("italic"),
      underline: e.isActive("underline"),
      strike: e.isActive("strike"),
      bulletList: e.isActive("bulletList"),
      orderedList: e.isActive("orderedList"),
      blockquote: e.isActive("blockquote"),
      link: e.isActive("link"),
      canUndo: e.can().undo(),
      canRedo: e.can().redo(),
    }),
  });

  const setBlock = (block: BlockType) => {
    const chain = editor.chain().focus();
    if (block === "paragraph") chain.setParagraph().run();
    else chain.setHeading({ level: block === "h2" ? 2 : 3 }).run();
  };

  return (
    <div className={styles.toolbar} role="toolbar" aria-label={`Định dạng ${label}`}>
      <Dropdown
        className={styles.blockSelect}
        aria-label="Kiểu đoạn"
        value={state.block}
        keepFocusOutside
        onValueChange={(v) => setBlock(v as BlockType)}
        options={[
          { value: "paragraph", label: "Đoạn văn" },
          { value: "h2", label: "Tiêu đề mục" },
          { value: "h3", label: "Tiêu đề nhỏ" },
        ]}
      />
      <span className={styles.separator} aria-hidden />
      <ToolButton
        icon="bold"
        label="In đậm"
        shortcut="Ctrl+B"
        active={state.bold}
        onClick={() => editor.chain().focus().toggleBold().run()}
      />
      <ToolButton
        icon="italic"
        label="In nghiêng"
        shortcut="Ctrl+I"
        active={state.italic}
        onClick={() => editor.chain().focus().toggleItalic().run()}
      />
      <ToolButton
        icon="underline"
        label="Gạch chân"
        shortcut="Ctrl+U"
        active={state.underline}
        onClick={() => editor.chain().focus().toggleUnderline().run()}
      />
      <ToolButton
        icon="strikethrough"
        label="Gạch ngang"
        shortcut="Ctrl+Shift+S"
        active={state.strike}
        onClick={() => editor.chain().focus().toggleStrike().run()}
      />
      <span className={styles.separator} aria-hidden />
      <ToolButton
        icon="list-bullet"
        label="Danh sách dấu chấm"
        shortcut="Ctrl+Shift+8"
        active={state.bulletList}
        onClick={() => editor.chain().focus().toggleBulletList().run()}
      />
      <ToolButton
        icon="list-number"
        label="Danh sách đánh số"
        shortcut="Ctrl+Shift+7"
        active={state.orderedList}
        onClick={() => editor.chain().focus().toggleOrderedList().run()}
      />
      <ToolButton
        icon="quote"
        label="Trích dẫn"
        shortcut="Ctrl+Shift+B"
        active={state.blockquote}
        onClick={() => editor.chain().focus().toggleBlockquote().run()}
      />
      <ToolButton
        icon="divider"
        label="Đường kẻ ngang"
        onClick={() => editor.chain().focus().setHorizontalRule().run()}
      />
      <LinkButton editor={editor} active={state.link} />
      <span className={styles.spacer} />
      <ToolButton
        icon="undo"
        label="Hoàn tác"
        shortcut="Ctrl+Z"
        disabled={!state.canUndo}
        onClick={() => editor.chain().focus().undo().run()}
      />
      <ToolButton
        icon="redo"
        label="Làm lại"
        shortcut="Ctrl+Shift+Z"
        disabled={!state.canRedo}
        onClick={() => editor.chain().focus().redo().run()}
      />
    </div>
  );
}

function ToolButton({
  icon,
  label,
  shortcut,
  active,
  disabled,
  onClick,
  ...rest
}: {
  icon: IconName;
  label: string;
  shortcut?: string;
  active?: boolean;
  disabled?: boolean;
  onClick?: () => void;
} & React.ButtonHTMLAttributes<HTMLButtonElement>) {
  return (
    <Tooltip content={shortcut ? `${label} (${shortcut})` : label}>
      <button
        type="button"
        className={[styles.tool, active ? styles.active : ""].join(" ")}
        aria-label={label}
        aria-pressed={active === undefined ? undefined : active}
        disabled={disabled}
        // Giữ vùng chọn trong trình soạn thảo khi bấm nút
        onMouseDown={(e) => e.preventDefault()}
        onClick={onClick}
        {...rest}
      >
        <Icon name={icon} size={20} />
      </button>
    </Tooltip>
  );
}

/** Gắn / sửa / bỏ liên kết cho chữ đang chọn. */
function LinkButton({ editor, active }: { editor: Editor; active: boolean }) {
  const [open, setOpen] = useState(false);
  const [href, setHref] = useState("");
  const inputId = useId();

  const apply = () => {
    const normalized = normalizeHref(href);
    const chain = editor.chain().focus().extendMarkRange("link");
    if (normalized) chain.setLink({ href: normalized }).run();
    else chain.unsetLink().run();
    setOpen(false);
  };

  return (
    <Popover.Root
      open={open}
      onOpenChange={(next) => {
        if (next) setHref((editor.getAttributes("link").href as string | undefined) ?? "");
        setOpen(next);
      }}
    >
      <Popover.Trigger asChild>
        <button
          type="button"
          className={[styles.tool, active ? styles.active : ""].join(" ")}
          aria-label="Liên kết"
          aria-pressed={active}
          title="Liên kết (Ctrl+K)"
          onMouseDown={(e) => e.preventDefault()}
        >
          <Icon name="link" size={20} />
        </button>
      </Popover.Trigger>
      <Popover.Portal>
        <Popover.Content className={styles.linkPopover} sideOffset={6} align="start">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              apply();
            }}
          >
            <label htmlFor={inputId} className={styles.label}>
              Địa chỉ liên kết
            </label>
            <input
              id={inputId}
              className={styles.linkInput}
              value={href}
              onChange={(e) => setHref(e.target.value)}
              placeholder="https://… hoặc email"
              autoFocus
            />
            <div className={styles.linkActions}>
              {active && (
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => {
                    editor.chain().focus().extendMarkRange("link").unsetLink().run();
                    setOpen(false);
                  }}
                >
                  Bỏ liên kết
                </Button>
              )}
              <Button type="submit" size="sm">
                Áp dụng
              </Button>
            </div>
          </form>
        </Popover.Content>
      </Popover.Portal>
    </Popover.Root>
  );
}
