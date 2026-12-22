"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { breadcrumbsFor } from "@/lib/navigation";
import styles from "./Breadcrumbs.module.css";

/** Đường dẫn đầu trang theo wireframe: "Nhóm menu / Màn hình / Trang con". */
export function Breadcrumbs() {
  const crumbs = breadcrumbsFor(usePathname());
  if (crumbs.length === 0) return null;
  return (
    <nav aria-label="Đường dẫn">
      <ol className={styles.list}>
        {crumbs.map((crumb, i) => (
          <li key={crumb.label} aria-current={i === crumbs.length - 1 ? "page" : undefined}>
            {crumb.href ? <Link href={crumb.href}>{crumb.label}</Link> : crumb.label}
          </li>
        ))}
      </ol>
    </nav>
  );
}
