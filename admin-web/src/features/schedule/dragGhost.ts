/**
 * Ảnh khi kéo (ADM-05 AC-01): trình duyệt chụp cả khung chữ nhật của phần tử nên bo góc lộ nền
 * trắng. Dùng bản sao đặt ngoài màn hình, giữ nền và bo góc của phần tử gốc, làm ảnh kéo.
 */
export function setDragGhost(e: React.DragEvent<HTMLElement>) {
  const el = e.currentTarget;
  const rect = el.getBoundingClientRect();
  const style = getComputedStyle(el);
  const ghost = el.cloneNode(true) as HTMLElement;
  Object.assign(ghost.style, {
    position: "fixed",
    top: "-1000px",
    left: "-1000px",
    width: `${rect.width}px`,
    height: `${rect.height}px`,
    margin: "0",
    background: style.backgroundColor,
    borderRadius: style.borderRadius,
    pointerEvents: "none",
  });
  document.body.appendChild(ghost);
  e.dataTransfer.setDragImage(ghost, e.clientX - rect.left, e.clientY - rect.top);
  // Trình duyệt đã chụp xong ở khung hình kế tiếp
  setTimeout(() => ghost.remove(), 0);
}
