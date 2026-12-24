// Tạo dữ liệu mẫu để chụp màn hình SRS (không dùng dữ liệu thật).
// Chạy trên database riêng (vd gotogether_shots) với backend dev ở cổng riêng, KHÔNG chạy trên gotogether_dev.
// Cách dùng: SHOTS_API=http://localhost:8089/api/v1 SHOTS_DB=gotogether_shots PHOTO_DIR=... node scripts/screenshots/seed.mjs
import {execSync} from 'node:child_process';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';

const API = process.env.SHOTS_API;
const DB = process.env.SHOTS_DB;
const PHOTO_DIR = process.env.PHOTO_DIR;
const PASSWORD = 'Gotogether@1';
if (!API || !DB || !PHOTO_DIR || DB === 'gotogether_dev') throw new Error('Cần SHOTS_API, SHOTS_DB (khác gotogether_dev), PHOTO_DIR');

const sql = (q) => execSync(`psql -h localhost -U gotogether -d ${DB} -qAt -1 -v ON_ERROR_STOP=1`, {input: q}).toString().trim();
// BCrypt của "123456" để đặt sẵn mã OTP cho tài khoản giả
// (PrehashedBCryptPasswordEncoder: SHA-256 → base64 → BCrypt)
const OTP_PREHASH = createHash('sha256').update('123456').digest('base64');
const OTP_HASH = execSync(`htpasswd -bnBC 10 "" '${OTP_PREHASH}'`).toString().trim().replace(/^:/, '').replace(/^\$2y/, '$2a');

async function call(method, path, {token, body, form} = {}) {
  const headers = {};
  if (token) headers.authorization = 'Bearer ' + token;
  let payload;
  if (form) payload = form;
  else if (body !== undefined) { headers['content-type'] = 'application/json'; payload = JSON.stringify(body); }
  const res = await fetch(API + path, {method, headers, body: payload});
  const text = await res.text();
  if (!res.ok) throw new Error(`${method} ${path} → ${res.status} ${text}`);
  return text ? JSON.parse(text) : null;
}

// ---------- 1. Mùa, nhiệm vụ ----------
function prepareSeasons() {
  // Chạy trên database mới tạo (Liquibase dev-seed vừa chạy), không tự dọn để tránh xóa nhầm
  if (+sql('SELECT count(*) FROM app_user') > 0) throw new Error('Database đã có người dùng: tạo lại database rồi chạy lại');
  sql(`
    DELETE FROM mission_schedule;
    UPDATE season SET name = 'Mùa 2' WHERE city_id = 1;
    INSERT INTO season (name, start_date, end_date, city_id, published_at, finalized_at, finalized_by, poster_opened_at, created_by)
      VALUES ('Mùa 1', DATE '2026-09-07', DATE '2026-11-29', 1, now(), TIMESTAMPTZ '2026-11-30 00:05+07', 'system', TIMESTAMPTZ '2026-11-30 00:05+07', 'shots');
    INSERT INTO season_week (season_id, week_no, start_at, end_at)
      SELECT s.id, g, (s.start_date + (g - 1) * 7)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh',
             ((s.start_date + g * 7)::timestamp - interval '1 second') AT TIME ZONE 'Asia/Ho_Chi_Minh'
      FROM season s, generate_series(1, 12) g WHERE s.created_by = 'shots';
    INSERT INTO mission (code, city_id, title, description, mission_type, latitude, longitude, radius_m, address, difficulty, is_sponsored, source, show_proposer_name, status, created_by)
    SELECT 'HN-S' || lpad(g::text, 2, '0'), 1, t.title, t.descr, 'SINGLE_POINT', t.lat, t.lng, 150, t.addr, t.diff, false, 'INTERNAL', false, 'READY', 'shots'
    FROM (VALUES
      (1, 'Ngắm hoàng hôn Hồ Tây', 'Cả nhóm ra Hồ Tây lúc chiều muộn, chụp ảnh kép khi mặt trời xuống.', 21.0545, 105.8264, 'Đường Thanh Niên, Ba Đình', 'EASY'),
      (2, 'Uống cà phê trứng phố cổ', 'Tìm một quán cà phê trứng trong phố cổ, mỗi người một cốc.', 21.0336, 105.8510, 'Hàng Gai, Hoàn Kiếm', 'EASY'),
      (3, 'Đi chợ đêm Đồng Xuân', 'Dạo chợ đêm, cả nhóm cùng thử một món ăn vặt chưa ai ăn.', 21.0381, 105.8494, 'Chợ Đồng Xuân, Hoàn Kiếm', 'MEDIUM'),
      (4, 'Thăm Văn Miếu', 'Cả nhóm vào Văn Miếu, tìm tấm bia mình thích nhất.', 21.0285, 105.8356, '58 Quốc Tử Giám, Đống Đa', 'MEDIUM'),
      (5, 'Đạp xe cầu Long Biên', 'Thuê xe đạp đi qua cầu Long Biên và chụp ảnh kép giữa cầu.', 21.0434, 105.8590, 'Cầu Long Biên', 'HARD'),
      (6, 'Leo lên đỉnh Lotte', 'Lên đài quan sát ngắm toàn cảnh thành phố.', 21.0318, 105.8127, '54 Liễu Giai, Ba Đình', 'HARD')
    ) AS t(g, title, descr, lat, lng, addr, diff);
  `);
}

const missionId = (code) => +sql(`SELECT id FROM mission WHERE code = '${code}'`);
const weekId = (city, seasonName, weekNo) => +sql(`SELECT w.id FROM season_week w JOIN season s ON s.id = w.season_id WHERE s.city_id = ${city} AND s.name = '${seasonName}' AND w.week_no = ${weekNo}`);
const currentWeek = (city) => sql(`SELECT w.id || ',' || s.id FROM season_week w JOIN season s ON s.id = w.season_id WHERE s.city_id = ${city} AND now() BETWEEN w.start_at AND w.end_at`).split(',').map(Number);

function schedule(city, codes) {
  const [wk, season] = currentWeek(city);
  const slots = ['EASY', 'MEDIUM', 'HARD'];
  return codes.map((code, i) => +sql(`INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id, created_by)
    VALUES (${season}, ${wk}, ${city}, '${slots[i]}', ${missionId(code)}, 'shots') RETURNING id`));
}

// Chuyển lịch và lượt hoàn thành của tuần hiện tại về một tuần đã qua (giữ nguyên thứ trong tuần, giờ).
function moveToWeek(scheduleIds, city, seasonName, weekNo) {
  const target = weekId(city, seasonName, weekNo);
  const [cur] = currentWeek(city);
  const ids = scheduleIds.join(',');
  sql(`
    WITH d AS (SELECT (SELECT start_at FROM season_week WHERE id = ${target}) - (SELECT start_at FROM season_week WHERE id = ${cur}) AS shift,
                      (SELECT season_id FROM season_week WHERE id = ${target}) AS season)
    UPDATE mission_completion c SET season_week_id = ${target}, season_id = d.season, completed_at = c.completed_at + d.shift FROM d WHERE c.mission_schedule_id IN (${ids});
    WITH d AS (SELECT (SELECT start_at FROM season_week WHERE id = ${target}) - (SELECT start_at FROM season_week WHERE id = ${cur}) AS shift,
                      (SELECT season_id FROM season_week WHERE id = ${target}) AS season)
    UPDATE stamp st SET season_week_id = ${target}, season_id = d.season, awarded_at = st.awarded_at + d.shift FROM d, mission_completion c WHERE st.completion_id = c.id AND c.mission_schedule_id IN (${ids});
    WITH d AS (SELECT (SELECT start_at FROM season_week WHERE id = ${target}) - (SELECT start_at FROM season_week WHERE id = ${cur}) AS shift)
    UPDATE mission_attempt a SET checkin_at = a.checkin_at + d.shift, submit_deadline_at = a.submit_deadline_at + d.shift, finished_at = a.finished_at + d.shift FROM d WHERE a.mission_schedule_id IN (${ids});
    UPDATE mission_schedule SET season_week_id = ${target}, season_id = (SELECT season_id FROM season_week WHERE id = ${target}) WHERE id IN (${ids});
    -- Vào nhóm trước lượt đầu tiên, nếu không ADM-02 không tính nhóm đó là nhóm hoạt động
    UPDATE group_member m SET joined_at = least(m.joined_at, (SELECT min(c.completed_at) - interval '1 day' FROM mission_completion c WHERE c.group_id = m.group_id)) WHERE m.city_id = ${city};
  `);
}

// ---------- 2. Người chơi ----------
const PEOPLE = [
  ['minhanh', 'Minh Anh', 'FEMALE', '2001-05-14'], ['hoangnam', 'Hoàng Nam', 'MALE', '2000-02-03'],
  ['thulinh', 'Thu Linh', 'FEMALE', '2002-09-21'], ['quocbao', 'Quốc Bảo', 'MALE', '1999-11-30'],
  ['giahan', 'Gia Hân', 'FEMALE', '2003-01-08'], ['ducanh', 'Đức Anh', 'MALE', '1998-07-17'],
  ['phuongvy', 'Phương Vy', 'FEMALE', '2001-12-02'], ['tuankiet', 'Tuấn Kiệt', 'MALE', '2000-04-25'],
  ['ngocmai', 'Ngọc Mai', 'FEMALE', '2002-03-11'], ['khanhlinh', 'Khánh Linh', 'FEMALE', '2001-08-19'],
  ['baolong', 'Bảo Long', 'MALE', '1997-10-05'], ['thanhtruc', 'Thanh Trúc', 'FEMALE', '2002-06-28'],
];
const users = {};
async function createUser([username, name, gender, birth], i, {profile = true} = {}) {
  const email = username + '@example.com';
  const device = {deviceId: 'shots-' + username, deviceName: 'iPhone', platform: 'IOS'};
  await call('POST', '/auth/register/email', {body: {email, acceptTerms: true, acceptSensitiveData: true, device}});
  sql(`UPDATE email_otp SET code_hash = '${OTP_HASH}' WHERE email_normalized = '${email}' AND verified_at IS NULL AND invalidated_at IS NULL`);
  const v = await call('POST', '/auth/otp/verify', {body: {email, flow: 'REGISTER', code: '123456'}});
  const r = await call('POST', '/auth/register/complete', {body: {verificationToken: v.verificationToken, username, password: PASSWORD, device}});
  const token = r.tokens.accessToken;
  if (!profile) return; // APP-05: tài khoản vừa đăng ký, chưa tạo hồ sơ
  await call('PUT', '/app/me/profile', {token, body: {displayName: name, birthDate: birth, gender, mainCityId: 1, avatarAction: 'KEEP'}});
  const id = +sql(`SELECT id FROM app_user WHERE username = '${username}'`);
  users[username] = {id, token, name, device: device.deviceId};
}

// ---------- 3. Nhóm ----------
async function createGroup(leader, name, city, members) {
  const g = await call('POST', '/app/groups', {token: users[leader].token, body: {name, cityId: city}});
  for (const m of members) {
    await call('POST', '/app/groups/join-requests', {token: users[m].token, body: {code: g.inviteCode, deviceId: users[m].device}});
  }
  const manage = await call('GET', `/app/groups/${g.id}/manage`, {token: users[leader].token});
  for (const r of manage.requests) await call('POST', `/app/groups/${g.id}/join-requests/${r.id}/approve`, {token: users[leader].token});
  return g.id;
}

// ---------- 4. Làm nhiệm vụ ----------
let photoNo = 0;
async function complete(user, groupId, code) {
  const m = sql(`SELECT coalesce(latitude, 21.0285) || ',' || coalesce(longitude, 105.8542) FROM mission WHERE code = '${code}'`).split(',').map(Number);
  const c = await call('POST', `/app/missions/${missionId(code)}/checkin`, {token: users[user].token, body: {groupId, latitude: m[0], longitude: m[1], accuracyM: 8, mocked: false}});
  const form = new FormData();
  const file = PHOTO_DIR + '/p' + ((photoNo++ % 16) + 1) + '.jpg';
  form.append('photo', new Blob([readFileSync(file)], {type: 'image/jpeg'}), 'photo.jpg');
  await call('POST', `/app/attempts/${c.attemptId}/submit?faceCount=3`, {token: users[user].token, form});
}

async function main() {
  prepareSeasons();
  for (const [i, p] of PEOPLE.entries()) await createUser(p, i);
  const g1 = await createGroup('minhanh', 'Nhóm Đi Đâu Đó', 1, ['hoangnam', 'thulinh', 'quocbao', 'giahan']);
  const g2 = await createGroup('ducanh', 'Mây Lang Thang', 1, ['phuongvy', 'tuankiet']);
  const g3 = await createGroup('ngocmai', 'Đi Là Chụp', 1, ['khanhlinh', 'baolong']);
  await createGroup('minhanh', 'Sài Gòn Rong Chơi', 2, ['thulinh']);
  // thanhtruc không vào nhóm nào: dùng chụp trạng thái chưa có nhóm

  // Mùa 1 (đã kết thúc): 2 tuần có lượt hoàn thành, để có poster cuối mùa
  let s = schedule(1, ['HN-S01', 'HN-S03', 'HN-S05']);
  await complete('minhanh', g1, 'HN-S01'); await complete('hoangnam', g1, 'HN-S03'); await complete('thulinh', g1, 'HN-S05');
  await complete('ducanh', g2, 'HN-S01'); await complete('ngocmai', g3, 'HN-S03');
  moveToWeek(s, 1, 'Mùa 1', 10);
  s = schedule(1, ['HN-S02', 'HN-S04', 'HN-S06']);
  await complete('minhanh', g1, 'HN-S02'); await complete('quocbao', g1, 'HN-S04');
  await complete('phuongvy', g2, 'HN-S02'); await complete('ducanh', g2, 'HN-S06');
  moveToWeek(s, 1, 'Mùa 1', 11);
  // Mùa 2 (đang chạy): tuần 1–3
  const rounds = [['HN-0004', 'HN-0007', 'HN-0010', 1], ['HN-0005', 'HN-0008', 'HN-0011', 2], ['HN-0006', 'HN-0009', 'HN-0012', 3]];
  for (const [e, m, h, wk] of rounds) {
    s = schedule(1, [e, m, h]);
    await complete('minhanh', g1, e); await complete('giahan', g1, m); if (wk !== 2) await complete('hoangnam', g1, h);
    await complete('ducanh', g2, e); if (wk === 3) await complete('tuankiet', g2, m);
    await complete('ngocmai', g3, m); await complete('baolong', g3, h);
    moveToWeek(s, 1, 'Mùa 2', wk);
  }
  // Tuần hiện tại: nhóm 1 đã làm 1 nhiệm vụ Dễ, còn Vừa và Khó
  schedule(1, ['HN-0001', 'HN-0002', 'HN-0003']);
  schedule(2, ['HCM-0001', 'HCM-0002', 'HCM-0003']);
  schedule(3, ['DN-0001', 'DN-0002', 'DN-0003']);
  await complete('minhanh', g1, 'HN-0001');
  await complete('ducanh', g2, 'HN-0001'); await complete('phuongvy', g2, 'HN-0002');

  // Đề xuất nhiệm vụ của Minh Anh
  const t = users.minhanh.token;
  const props = [
    ['Thả diều ở bãi giữa sông Hồng', 'Cả nhóm mang diều ra bãi giữa, ai thả cao nhất thắng.', 21.0459, 105.8615, 'Bãi giữa sông Hồng', 'MEDIUM'],
    ['Ăn kem Tràng Tiền', 'Mỗi người chọn một vị kem khác nhau rồi đổi cho nhau nếm.', 21.0252, 105.8541, '35 Tràng Tiền, Hoàn Kiếm', 'EASY'],
    ['Đi bộ một vòng hồ Trúc Bạch', 'Đi bộ hết một vòng hồ và chụp ảnh ở cây cầu nhỏ.', 21.0468, 105.8395, 'Hồ Trúc Bạch, Ba Đình', 'EASY'],
  ];
  for (const [title, description, latitude, longitude, address, difficulty] of props) {
    await call('POST', '/app/proposals', {token: t, body: {title, description, cityId: 1, free: false, latitude, longitude, address, difficulty}});
  }
  // Quản trị viên duyệt 1, yêu cầu bổ sung 1, giữ 1 chờ duyệt (ADM-07)
  const admin = await call('POST', '/auth/admin/login', {body: {email: process.env.SHOTS_ADMIN_EMAIL ?? 'admin@gotogether.local', password: process.env.SHOTS_ADMIN_PASSWORD ?? 'Admin@123'}});
  const decide = async (id, decision, note, checklist) => {
    await call('POST', `/admin/proposals/${id}/review`, {token: admin.accessToken});
    await call('POST', `/admin/proposals/${id}/decision`, {token: admin.accessToken, body: {decision, note, checklist}});
  };
  await decide(1, 'NEEDS_INFO', 'Bạn bổ sung giờ nên đi (bãi giữa ngập khi nước lên) giúp mình nhé.', []);
  await decide(2, 'APPROVE', 'Ý tưởng hay, sẽ xếp vào lịch các tuần tới.', ['SAFE', 'LEGAL', 'AGE_16', 'NO_HIDDEN_ADS', 'VERIFIABLE']);

  // Yêu cầu tham gia nhóm đang chờ trưởng nhóm duyệt (APP-16)
  const g1Code = (await call('GET', `/app/groups/${g1}/invite`, {token: users.minhanh.token})).inviteCode;
  await call('POST', '/app/groups/join-requests', {token: users.thanhtruc.token, body: {code: g1Code, deviceId: users.thanhtruc.device}});

  // Tài khoản mới đăng ký, chưa có hồ sơ: mở app vào thẳng APP-05 Tạo hồ sơ
  await createUser(['lananh'], 0, {profile: false});

  console.log('Xong. Mật khẩu mọi tài khoản:', PASSWORD, '– đăng nhập: minhanh');
}

main().catch(e => { console.error(e); process.exit(1); });
