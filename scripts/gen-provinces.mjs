// Đóng gói ranh giới 34 tỉnh / thành sau sáp nhập (ADM-18) vào resource của backend.
//   node scripts/gen-provinces.mjs
// Nguồn: thanglequoc/vietnamese-provinces-database (MIT), ghim theo commit để chạy lại ra đúng dữ liệu.
// Muốn cập nhật ranh giới: đổi SOURCE_COMMIT rồi chạy lại, xem kỹ diff.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const REPO = "thanglequoc/vietnamese-provinces-database";
const SOURCE_COMMIT = "8b78ba5118715e1fa81769286724db79346abf52";
const EXPECTED = 34;

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const out = join(root, "backend/src/main/resources/geo/vn-provinces.json");

async function get(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Không tải được ${url}: ${res.status}`);
  return res.json();
}

const tree = await get(`https://api.github.com/repos/${REPO}/git/trees/${SOURCE_COMMIT}?recursive=1`);
const paths = tree.tree.map((n) => n.path).filter((p) => /^json\/geojson\/[^/]+\/[^/]+\.geojson$/.test(p));
if (paths.length !== EXPECTED) throw new Error(`Cần ${EXPECTED} tỉnh, nguồn có ${paths.length}`);

const provinces = [];
for (const path of paths) {
  const data = await get(`https://raw.githubusercontent.com/${REPO}/${SOURCE_COMMIT}/${path}`);
  const feature = data.type === "FeatureCollection" ? data.features[0] : data;
  const { type, coordinates } = feature.geometry;
  provinces.push({
    code: feature.properties.code,
    name: feature.properties.fullName,
    shortName: feature.properties.name,
    // Luôn lưu dạng MultiPolygon: đa giác → vòng → [kinh độ, vĩ độ]
    coordinates: type === "Polygon" ? [coordinates] : coordinates,
  });
}
provinces.sort((a, b) => a.code.localeCompare(b.code));

mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, JSON.stringify({ source: `${REPO}@${SOURCE_COMMIT} (MIT)`, provinces }) + "\n");
console.log(`✓ ${provinces.length} tỉnh / thành → ${out}`);
