#!/usr/bin/env node
// Kiểm tra model của app (freezed, mobile/lib/**/domain) khớp với contracts/openapi/gotogether-api.yaml.
// Chạy: node scripts/check-mobile-models.mjs   (không cần cài thêm thư viện; lệch thì exit 1)
//
// Ghép model với schema theo endpoint, không theo tên: đọc các API retrofit của app
// (`@GET('/app/home') Future<HomeData> …`), lấy schema phản hồi / nội dung gửi của đúng endpoint đó
// trong OpenAPI, rồi đi tiếp vào từng model con theo tên trường.
//
// - App nhận: trường app đọc phải có trong schema; trường app bắt buộc (không nullable, không có
//   @Default) thì schema phải có trong `required` và không nullable, nếu không app lỗi khi đọc JSON.
// - App gửi: trường app gửi phải có trong schema; trường `required` của schema thì app phải luôn gửi.
// - Cả hai: kiểu JSON (string, integer, number, boolean, array, object) phải khớp.
// - Không kiểm: giá trị enum, định dạng chuỗi (date-time…), tham số query / path, multipart, phản hồi lỗi.
import { readdirSync, readFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

// ---------- Ngoại lệ: mỗi dòng phải có lý do; dòng không còn cần thì script báo để xóa ----------

/** Trường chỉ dùng trong app, máy chủ không trả. */
export const CLIENT_ONLY_FIELDS = {
  "HomeData.clockOffset": "App tự tính (giờ máy chủ trừ giờ máy) sau khi nhận phản hồi, luôn có @Default",
};

/** Model có fromJson nhưng không API retrofit nào dùng. */
export const MODELS_WITHOUT_API = {};

// ---------- YAML: phần cú pháp mà file OpenAPI dùng; gặp cú pháp lạ thì báo lỗi, không đoán ----------

export function parseYaml(text) {
  const raw = text.split(/\r?\n/);
  let i = 0;
  const fail = (msg) => {
    throw new Error(`YAML dòng ${i + 1}: ${msg}`);
  };
  const indentOf = (line) => line.length - line.trimStart().length;
  const isBlank = (line) => /^\s*(#.*)?$/.test(line);
  const skipBlank = () => {
    while (i < raw.length && isBlank(raw[i])) i++;
  };

  /** Bỏ chú thích cuối dòng, không đụng `#` trong chuỗi có nháy. */
  const stripComment = (s) => {
    let quote = null;
    for (let k = 0; k < s.length; k++) {
      const ch = s[k];
      if (quote) {
        if (ch === "\\" && quote === '"') k++;
        else if (ch === quote) quote = null;
      } else if ((ch === '"' || ch === "'") && (k === 0 || /[\s[{,:]/.test(s[k - 1]))) quote = ch;
      else if (ch === "#" && (k === 0 || /\s/.test(s[k - 1]))) return s.slice(0, k).trimEnd();
    }
    return s.trimEnd();
  };

  const scalar = (s) => {
    if (s === "" || s === "~" || s === "null") return null;
    if (s === "true") return true;
    if (s === "false") return false;
    if (/^[-+]?\d+(\.\d+)?$/.test(s)) return Number(s);
    if (/^[&*!%@`]/.test(s)) fail(`chưa hỗ trợ cú pháp: ${s}`);
    return s;
  };

  /** Đọc chuỗi có nháy bắt đầu ở [pos]; trả [giá trị, vị trí sau nháy đóng]. */
  const quoted = (s, pos) => {
    const q = s[pos];
    let k = pos + 1;
    for (; k < s.length; k++) {
      if (q === '"' && s[k] === "\\") k++;
      else if (s[k] === q) {
        if (q === "'" && s[k + 1] === "'") k++;
        else break;
      }
    }
    if (k >= s.length) fail("chuỗi thiếu nháy đóng");
    const body = s.slice(pos, k + 1);
    return [q === '"' ? JSON.parse(body) : body.slice(1, -1).replaceAll("''", "'"), k + 1];
  };

  /** `{ a: 1, b: [x, y] }` trên một dòng logic. */
  const flow = (s) => {
    let p = 0;
    const ws = () => {
      while (/\s/.test(s[p] ?? "")) p++;
    };
    const plain = (stop) => {
      const from = p;
      while (p < s.length && !stop(s[p], s[p + 1])) p++;
      return s.slice(from, p).trim();
    };
    const value = () => {
      ws();
      if (s[p] === "{") {
        p++;
        const out = {};
        for (;;) {
          ws();
          if (s[p] === "}") return p++, out;
          let key;
          if (s[p] === '"' || s[p] === "'") [key, p] = quoted(s, p);
          else key = plain((c, n) => (c === ":" && (n === undefined || /\s/.test(n))) || c === "}" || c === ",");
          ws();
          if (s[p] === ":") {
            p++;
            setKey(out, key, value());
            ws();
          } else setKey(out, key, null); // `{ a: 1, b }`: YAML hiểu b là khóa có giá trị null
          if (s[p] === ",") p++;
          else if (s[p] !== "}") fail("thiếu , hoặc }");
        }
      }
      if (s[p] === "[") {
        p++;
        const out = [];
        for (;;) {
          ws();
          if (s[p] === "]") return p++, out;
          out.push(value());
          ws();
          if (s[p] === ",") p++;
          else if (s[p] !== "]") fail("thiếu , hoặc ]");
        }
      }
      if (s[p] === '"' || s[p] === "'") {
        const [v, end] = quoted(s, p);
        p = end;
        return v;
      }
      return scalar(plain((c) => c === "," || c === "}" || c === "]"));
    };
    const out = value();
    ws();
    if (p < s.length) fail(`thừa ký tự: ${s.slice(p)}`);
    return out;
  };

  const setKey = (map, key, value) => {
    if (Object.hasOwn(map, key)) fail(`trùng khóa "${key}"`);
    map[key] = value;
  };

  const flowClosed = (s) => {
    let depth = 0;
    for (let k = 0; k < s.length; k++) {
      if ((s[k] === '"' || s[k] === "'") && /[\s[{,:]/.test(s[k - 1] ?? " ")) k = quoted(s, k)[1] - 1;
      else if ("{[".includes(s[k])) depth++;
      else if ("}]".includes(s[k])) depth--;
    }
    return depth === 0;
  };

  /** Giá trị nằm sau `key:` hoặc `- `; [indent] là thụt lề của dòng chứa nó, `i` đã qua dòng đó. */
  const inlineValue = (rest, indent, inMap) => {
    let s = stripComment(rest).trim();
    if (s === "") {
      skipBlank();
      if (i >= raw.length) return null;
      const next = indentOf(raw[i]);
      // Danh sách được viết cùng thụt lề với khóa cha
      if (next > indent || (inMap && next === indent && /^\s*-(\s|$)/.test(raw[i]))) return block(next);
      return null;
    }
    const scalarBlock = /^([|>])([-+]?)$/.exec(s);
    if (scalarBlock) {
      const lines = [];
      while (i < raw.length && (raw[i].trim() === "" || indentOf(raw[i]) > indent)) lines.push(raw[i++]);
      const pad = Math.min(...lines.filter((l) => l.trim()).map(indentOf));
      // Chỉ dùng cho mô tả: không phân biệt cách xuống dòng của | và >
      return lines.map((l) => l.slice(pad)).join("\n").trim();
    }
    if (s[0] === "{" || s[0] === "[") {
      while (!flowClosed(s)) {
        if (i >= raw.length) fail("thiếu } hoặc ]");
        s += ` ${stripComment(raw[i++]).trim()}`;
      }
      return flow(s);
    }
    if (s[0] === '"' || s[0] === "'") {
      const [v, end] = quoted(s, 0);
      if (s.slice(end).trim()) fail(`thừa ký tự: ${s.slice(end)}`);
      return v;
    }
    // Chuỗi trơn viết tiếp ở dòng dưới
    let more = false;
    while (i < raw.length && !isBlank(raw[i]) && indentOf(raw[i]) > indent) {
      s += ` ${stripComment(raw[i++]).trim()}`;
      more = true;
    }
    return more ? s : scalar(s);
  };

  const KEY = /^("(?:[^"\\]|\\.)*"|'(?:[^']|'')*'|[^\s"'{[#&*!|>%@`-][^#]*?|-[^\s][^#]*?):(?=\s|$)/;

  const block = (indent) => {
    const isList = /^\s*-(\s|$)/.test(raw[i]);
    const out = isList ? [] : {};
    for (;;) {
      skipBlank();
      if (i >= raw.length || indentOf(raw[i]) < indent) return out;
      const line = raw[i];
      if (indentOf(line) !== indent) fail("thụt lề không khớp");
      const body = line.slice(indent);
      if (isList !== /^-(\s|$)/.test(body)) {
        if (isList) return out;
        fail("lẫn danh sách và khóa");
      }
      if (isList) {
        const rest = body.slice(1).trimStart();
        const inner = indent + (body.length - rest.length);
        if (rest && !/^["'{[]/.test(rest) && KEY.test(rest)) {
          // `- key: value`: coi như một khối có thụt lề ở vị trí của key
          raw[i] = " ".repeat(inner) + rest;
          out.push(block(inner));
        } else {
          i++;
          out.push(inlineValue(rest, indent, false));
        }
      } else {
        const m = KEY.exec(body);
        if (!m) fail(`không đọc được: ${body}`);
        const key = /^["']/.test(m[1]) ? quoted(m[1], 0)[0] : m[1];
        i++;
        setKey(out, key, inlineValue(body.slice(m[0].length), indent, true));
      }
    }
  };

  skipBlank();
  const doc = block(indentOf(raw[i] ?? ""));
  if (i < raw.length) fail("thụt lề không khớp");
  return doc;
}

// ---------- Dart ----------

const CLOSE = { "(": ")", "{": "}", "[": "]", "<": ">" };

/** Bỏ chú thích một dòng và nhiều dòng, giữ nguyên chuỗi. */
const stripDartComments = (src) =>
  src.replace(/'(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*"|\/\/[^\n]*|\/\*[\s\S]*?\*\//g, (m) =>
    m[0] === "/" ? " " : m,
  );

/** `List<int>` khác phép so sánh `a < b`: dart format luôn để khoảng trắng quanh phép so sánh. */
const isGeneric = (s, k) => /[\w(]/.test(s[k + 1] ?? "");

/** Vị trí ngay sau dấu đóng ứng với dấu mở ở [pos]. */
function skipBalanced(s, pos) {
  const stack = [];
  for (let k = pos; k < s.length; k++) {
    const ch = s[k];
    if (ch === "'" || ch === '"') {
      for (k++; s[k] !== ch; k++) if (s[k] === "\\") k++;
    } else if (CLOSE[ch] && (ch !== "<" || isGeneric(s, k))) {
      stack.push(CLOSE[ch]);
    } else if (ch === stack.at(-1) && !(ch === ">" && s[k - 1] === "=")) {
      stack.pop();
      if (!stack.length) return k + 1;
    }
  }
  throw new Error(`Dart: thiếu dấu đóng cho "${s.slice(pos, pos + 40)}"`);
}

function splitTopLevel(s) {
  const parts = [];
  let from = 0;
  for (let k = 0; k < s.length; k++) {
    if (s[k] === "'" || s[k] === '"') {
      const q = s[k];
      for (k++; s[k] !== q; k++) if (s[k] === "\\") k++;
    } else if (CLOSE[s[k]] && (s[k] !== "<" || isGeneric(s, k))) k = skipBalanced(s, k) - 1;
    else if (s[k] === ",") {
      parts.push(s.slice(from, k));
      from = k + 1;
    }
  }
  return [...parts, s.slice(from)].map((p) => p.trim()).filter(Boolean);
}

/** Tách các annotation đứng đầu [s]: `{ annotations: [{name, args}], rest }`. */
function takeAnnotations(s) {
  const annotations = [];
  let rest = s.trim();
  for (let m; (m = /^@([\w.]+)\s*/.exec(rest)); ) {
    let end = m[0].length;
    let args = "";
    if (rest[end] === "(") {
      const close = skipBalanced(rest, end);
      args = rest.slice(end + 1, close - 1);
      end = close;
    }
    annotations.push({ name: m[1], args });
    rest = rest.slice(end).trim();
  }
  return { annotations, rest };
}

const namedArg = (args, name) => {
  const hit = splitTopLevel(args).find((a) => a.startsWith(`${name}:`));
  return hit?.slice(name.length + 1).trim();
};

/** `List<Foo>?` → `{ name: "List", args: [{ name: "Foo" }], nullable: true }`. */
function parseDartType(text) {
  let t = text.trim();
  const nullable = t.endsWith("?");
  if (nullable) t = t.slice(0, -1);
  const lt = t.indexOf("<");
  if (lt < 0) return { name: t, args: [], nullable };
  return { name: t.slice(0, lt), args: splitTopLevel(t.slice(lt + 1, -1)).map(parseDartType), nullable };
}

/** Model freezed có fromJson trong một file: `[{ name, file, includeIfNull, fields }]`. */
export function parseModels(source, file) {
  const src = stripDartComments(source);
  const models = [];
  for (const m of src.matchAll(/\bfactory\s+(\w+)\.fromJson\s*\(/g)) {
    const name = m[1];
    const where = `${file}: ${name}`;
    const cls = new RegExp(`\\bclass\\s+${name}\\b[^{]*\\{`).exec(src);
    if (!cls) throw new Error(`${where}: không tìm thấy class`);
    const open = cls.index + cls[0].length - 1;
    const body = src.slice(open + 1, skipBalanced(src, open) - 1);
    const ctor = new RegExp(`((?:@JsonSerializable\\([^)]*\\)\\s*)?)(?:const\\s+)?factory\\s+${name}\\s*\\(`).exec(body);
    if (!ctor) throw new Error(`${where}: chỉ hỗ trợ model freezed có "const factory ${name}({…})"`);
    if (/@JsonSerializable/.test(src.slice(Math.max(0, cls.index - 200), cls.index).split("}").at(-1)) || /fieldRename/.test(ctor[1])) {
      throw new Error(`${where}: chưa hỗ trợ cấu hình @JsonSerializable này`);
    }
    const paren = ctor.index + ctor[0].length - 1;
    const params = body.slice(paren + 1, skipBalanced(body, paren) - 1).trim();
    if (params && !(params.startsWith("{") && params.endsWith("}"))) {
      throw new Error(`${where}: chỉ hỗ trợ tham số có tên ({…})`);
    }
    const includeIfNull = namedArg(/\(([\s\S]*)\)/.exec(ctor[1])?.[1] ?? "", "includeIfNull") !== "false";
    const fields = splitTopLevel(params.slice(1, -1)).map((param) => {
      const { annotations, rest } = takeAnnotations(param);
      const decl = /^(required\s+)?([\s\S]+?)\s+(\w+)$/.exec(rest);
      if (!decl) throw new Error(`${where}: không đọc được tham số "${rest}"`);
      const key = annotations.find((a) => a.name === "JsonKey")?.args ?? "";
      const unsupported = ["readValue", "ignore"].find((k) => namedArg(key, k));
      if (unsupported) throw new Error(`${where}.${decl[3]}: chưa hỗ trợ @JsonKey(${unsupported})`);
      const jsonName = namedArg(key, "name");
      if (jsonName && !/^(['"]).*\1$/.test(jsonName)) throw new Error(`${where}.${decl[3]}: @JsonKey(name:) phải là chuỗi`);
      const type = parseDartType(decl[2]);
      return {
        dartName: decl[3],
        jsonName: jsonName ? jsonName.slice(1, -1) : decl[3],
        type,
        hasDefault: annotations.some((a) => a.name === "Default") || namedArg(key, "defaultValue") !== undefined,
        read: namedArg(key, "includeFromJson") !== "false",
        write: namedArg(key, "includeToJson") !== "false",
        customRead: namedArg(key, "fromJson") !== undefined,
        customWrite: namedArg(key, "toJson") !== undefined,
        omitNull: (namedArg(key, "includeIfNull") ?? String(includeIfNull)) === "false",
      };
    });
    models.push({ name, file, fields });
  }
  return models;
}

/** Phương thức retrofit trong một file: `[{ method, path, result, body, where }]`. */
export function parseApis(source, file) {
  const src = stripDartComments(source);
  const apis = [];
  for (const m of src.matchAll(/@(GET|POST|PUT|PATCH|DELETE)\(\s*(['"])(.*?)\2\s*\)/g)) {
    const { annotations, rest } = takeAnnotations(src.slice(m.index));
    const sig = /^Future<([\s\S]+?)>\s+(\w+)\s*\(/.exec(rest);
    const where = `${m[1]} ${m[3]}`;
    if (!sig) throw new Error(`${file}: không đọc được phương thức của ${where}`);
    const open = sig[0].length - 1;
    const params = rest.slice(open + 1, skipBalanced(rest, open) - 1);
    const all = splitTopLevel(params).flatMap((p) => (/^[{[]/.test(p) ? splitTopLevel(p.slice(1, -1)) : [p]));
    const body = all.map(takeAnnotations).find((p) => p.annotations.some((a) => a.name === "Body"));
    apis.push({
      method: m[1].toLowerCase(),
      path: m[3],
      where,
      file,
      raw: annotations.some((a) => a.name === "DioResponseType"),
      result: parseDartType(sig[1]),
      body: body && parseDartType(body.rest.replace(/^required\s+/, "").replace(/\s+\w+$/, "")),
    });
  }
  return apis;
}

// ---------- So khớp ----------

const DART_KIND = {
  String: "string",
  DateTime: "string",
  Uri: "string",
  int: "integer",
  Duration: "integer",
  double: "number",
  num: "number",
  bool: "boolean",
  List: "array",
  Set: "array",
  Map: "object",
};

export function check({ spec, models, apis, enums, clientOnly = {}, withoutApi = {} }) {
  const byName = new Map();
  for (const m of models) {
    if (byName.has(m.name)) throw new Error(`Trùng tên model ${m.name}: ${byName.get(m.name).file}, ${m.file}`);
    byName.set(m.name, m);
  }

  /** Theo `$ref`, gộp `allOf`, bỏ nhánh null của `oneOf` / `anyOf`. */
  const resolve = (node, seen = []) => {
    if (!node || typeof node !== "object") return {};
    let out = { ...node };
    if (node.$ref) {
      if (seen.includes(node.$ref)) throw new Error(`$ref vòng: ${node.$ref}`);
      const target = node.$ref.replace(/^#\//, "").split("/").reduce((o, k) => o?.[k], spec);
      if (!target) throw new Error(`Contract không có ${node.$ref}`);
      const { $ref, ...own } = node;
      out = { ...resolve(target, [...seen, $ref]), ...own };
    }
    for (const part of node.allOf ?? []) {
      const r = resolve(part, seen);
      out = {
        ...r,
        ...out,
        type: out.type ?? r.type,
        properties: { ...r.properties, ...out.properties },
        required: [...(r.required ?? []), ...(out.required ?? [])],
      };
    }
    for (const branches of [node.oneOf, node.anyOf].filter(Boolean)) {
      const real = branches.map((b) => resolve(b, seen));
      const values = real.filter((b) => b.type !== "null");
      if (values.length !== 1) throw new Error("Chưa hỗ trợ oneOf / anyOf có nhiều kiểu dữ liệu");
      out = { ...values[0], ...out, nullable: out.nullable || values[0].nullable || values.length < real.length };
    }
    if (Array.isArray(out.type)) {
      const types = out.type.filter((t) => t !== "null");
      if (types.length !== 1) throw new Error("Chưa hỗ trợ type có nhiều kiểu dữ liệu");
      out = { ...out, nullable: out.nullable || types.length < out.type.length, type: types[0] };
    }
    if (!out.type && out.properties) out.type = "object";
    return out;
  };

  const errors = new Map();
  const report = (key, msg, where) => {
    const line = `${key}: ${msg}`;
    if (!errors.has(line)) errors.set(line, where);
  };
  const reached = new Set();
  const usedClientOnly = new Set();
  const visited = new Set();

  const checkType = (type, schema, dir, where, at) => {
    const model = byName.get(type.name);
    const kind = model ? "object" : (DART_KIND[type.name] ?? (enums.has(type.name) ? "string" : null));
    if (type.name === "dynamic" || type.name === "Object") return;
    if (!kind) return report(at, `không biết kiểu Dart "${type.name}" ứng với kiểu JSON nào`, where);
    const same = kind === schema.type || (kind === "number" && schema.type === "integer" && dir === "read");
    if (!same) return report(at, `app dùng ${type.name} (${kind}), contract là ${schema.type ?? "không ghi kiểu"}`, where);
    if (model) checkModel(model, schema, dir, where);
    else if (kind === "array" && type.args[0]) checkType(type.args[0], resolve(schema.items), dir, where, `${at}[]`);
  };

  const checkModel = (model, schema, dir, where) => {
    reached.add(model.name);
    const props = schema.properties ?? {};
    const required = new Set(schema.required ?? []);
    const id = `${model.name}|${dir}|${JSON.stringify([props, [...required]])}`;
    if (visited.has(id)) return;
    visited.add(id);

    for (const f of model.fields) {
      if (dir === "read" ? !f.read : !f.write) continue;
      const at = `${model.name}.${f.dartName}`;
      const label = f.jsonName === f.dartName ? "" : ` (JSON "${f.jsonName}")`;
      if (!Object.hasOwn(props, f.jsonName)) {
        if (Object.hasOwn(clientOnly, at)) {
          usedClientOnly.add(at);
          // Máy chủ không trả trường này nên app phải tự đọc được khi thiếu
          if (dir === "read" && (f.hasDefault || f.type.nullable)) continue;
        }
        report(at, `contract không có trường này${label}`, where);
        continue;
      }
      const prop = resolve(props[f.jsonName]);
      const always = required.has(f.jsonName);
      if (dir === "read") {
        if (!f.type.nullable && !f.hasDefault && !f.customRead && (!always || prop.nullable)) {
          report(at, `app bắt buộc có${label}, contract ${always ? "cho phép null" : "không ghi trong required"}`, where);
        }
      } else if (always && !prop.nullable && f.type.nullable) {
        report(at, `contract bắt buộc có${label}, app có thể ${f.omitNull ? "không gửi" : "gửi null"}`, where);
      }
      if (!(dir === "read" ? f.customRead : f.customWrite)) checkType(f.type, prop, dir, where, at);
    }
    if (dir === "write") {
      const sent = new Set(model.fields.filter((f) => f.write).map((f) => f.jsonName));
      for (const name of required) {
        if (!sent.has(name)) report(model.name, `contract bắt buộc có "${name}", app không gửi`, where);
      }
    }
  };

  // `{groupId}` và `{id}` là cùng một đường dẫn
  const norm = (path) => path.replace(/\{[^}]*\}/g, "{}");
  const paths = new Map(Object.entries(spec.paths).map(([p, item]) => [norm(p), item]));
  const jsonOf = (holder) => holder?.content?.["application/json"]?.schema;
  const untyped = [];
  let checkedApis = 0;

  for (const api of apis) {
    const op = paths.get(norm(api.path))?.[api.method];
    if (!op) {
      report(api.where, "contract không có endpoint này", api.file);
      continue;
    }
    checkedApis++;
    if (api.body) {
      const schema = jsonOf(resolve(op.requestBody));
      if (api.body.name === "Map") untyped.push(api.where);
      else if (!schema) report(api.where, "app gửi JSON, contract không ghi requestBody", api.file);
      else checkType(api.body, resolve(schema), "write", api.where, `${api.where} (gửi)`);
    }
    if (api.result.name !== "void" && !api.raw) {
      const ok = Object.entries(op.responses ?? {}).filter(([code]) => /^2/.test(code));
      const schema = ok.map(([, r]) => jsonOf(resolve(r))).find(Boolean);
      if (api.result.name === "Map") untyped.push(api.where);
      else if (!schema) report(api.where, "app đọc JSON, contract không ghi schema phản hồi 2xx", api.file);
      else checkType(api.result, resolve(schema), "read", api.where, `${api.where} (nhận)`);
    }
  }

  const skipped = [];
  for (const m of models) {
    const listed = Object.hasOwn(withoutApi, m.name);
    if (reached.has(m.name)) {
      if (listed) report(m.name, "đã có API dùng, xóa khỏi MODELS_WITHOUT_API", "script");
    } else if (listed) skipped.push(m.name);
    else report(m.name, "không API retrofit nào dùng model này: xóa model hoặc ghi lý do vào MODELS_WITHOUT_API", m.file);
  }
  for (const name of Object.keys(withoutApi)) {
    if (!byName.has(name)) report(name, "không còn model này, xóa khỏi MODELS_WITHOUT_API", "script");
  }
  for (const at of Object.keys(clientOnly)) {
    if (!usedClientOnly.has(at)) report(at, "không còn cần bỏ qua, xóa khỏi CLIENT_ONLY_FIELDS", "script");
  }
  return { errors: [...errors], checked: reached.size, skipped, checkedApis, untyped };
}

// ---------- Chạy ----------

function main() {
  const root = join(dirname(fileURLToPath(import.meta.url)), "..");
  const lib = join(root, "mobile/lib");
  const files = readdirSync(lib, { recursive: true })
    .filter((f) => f.endsWith(".dart") && !/\.(g|freezed)\.dart$/.test(f))
    .sort()
    .map((f) => ({ file: relative(root, join(lib, f)), source: readFileSync(join(lib, f), "utf8") }));
  const spec = parseYaml(readFileSync(join(root, "contracts/openapi/gotogether-api.yaml"), "utf8"));
  const models = files.flatMap((f) => parseModels(f.source, f.file));
  const apis = files.filter((f) => f.source.includes("@RestApi(")).flatMap((f) => parseApis(f.source, f.file));
  const enums = new Set(files.flatMap((f) => [...f.source.matchAll(/^enum\s+(\w+)/gm)].map((m) => m[1])));
  if (!models.length || !apis.length) throw new Error("Không tìm thấy model hoặc API nào trong mobile/lib");

  const r = check({ spec, models, apis, enums, clientOnly: CLIENT_ONLY_FIELDS, withoutApi: MODELS_WITHOUT_API });
  console.log(`Model: ${models.length} (đã kiểm ${r.checked}, bỏ qua ${r.skipped.length}). API của app: ${r.checkedApis}/${apis.length} có trong contract.`);
  for (const [at, why] of Object.entries(CLIENT_ONLY_FIELDS)) console.log(`  bỏ qua trường ${at}: ${why}`);
  for (const name of r.skipped) console.log(`  bỏ qua model ${name}: ${MODELS_WITHOUT_API[name]}`);
  for (const where of r.untyped) console.log(`  chưa kiểm ${where}: app dùng Map, không có model`);
  if (!r.errors.length) return console.log("✓ Model của app khớp với OpenAPI");

  for (const [line, where] of r.errors) console.error(`✗ ${line}  [${where}]`);
  console.error(`\n${r.errors.length} chỗ lệch giữa mobile/lib và contracts/openapi/gotogether-api.yaml.`);
  if (process.env.GITHUB_ACTIONS) console.log(`::error::${r.errors.length} chỗ lệch giữa model app và OpenAPI. Chạy node scripts/check-mobile-models.mjs để xem.`);
  process.exitCode = 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main();
