import { DESIGNS } from "./designs.generated";

export const STORAGE_KEY = "gt-admin-design";

/** Chạy trước khi vẽ trang để không nháy màu bộ mặc định khi tải lại. */
export const DESIGN_INIT_SCRIPT = `try{var d=localStorage.getItem(${JSON.stringify(STORAGE_KEY)});if(${JSON.stringify(DESIGNS.map((d) => d.id))}.includes(d))document.documentElement.dataset.design=d}catch(e){}`;
