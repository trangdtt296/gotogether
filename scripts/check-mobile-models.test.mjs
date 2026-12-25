// Test cho check-mobile-models.mjs. Chạy: node --test scripts/check-mobile-models.test.mjs
import assert from "node:assert/strict";
import { test } from "node:test";
import { check, parseApis, parseModels, parseYaml } from "./check-mobile-models.mjs";

const SPEC = `
paths:
  /app/pets/{petId}:
    get:
      responses:
        "200":
          content:
            application/json:
              schema: { $ref: "#/components/schemas/PetResponse" }
    put:
      requestBody:
        content:
          application/json:
            schema:
              type: object
              required: [name]
              properties:
                name: { type: string }
                age: { type: integer }
      responses:
        "204": { description: OK }
components:
  schemas:
    PetResponse:
      type: object
      required: [id, name, owner, note]
      properties:
        id: { type: integer }
        name: { type: string, description: "Có {ngoặc}, dấu phẩy # và dấu thăng" }
        age: { type: integer }
        note: { type: [string, "null"] }
        owner:
          oneOf:
            - $ref: "#/components/schemas/Owner"
            - type: "null"
    Owner:
      type: object
      required: [name]
      properties:
        name: { type: string }
`;

const API = `
@RestApi()
abstract class PetApi {
  @GET('/app/pets/{id}')
  Future<Pet> get(@Path('id') int id);
  @PUT('/app/pets/{id}')
  Future<void> save(@Path('id') int id, @Body() SavePet body);
}`;

const model = (name, params) => `
@freezed
abstract class ${name} with _$${name} {
  const factory ${name}({${params}}) = _${name};
  factory ${name}.fromJson(Map<String, dynamic> json) => _$${name}FromJson(json);
  bool get small => 1 < 2;
}`;

const PET = "required int id, /// chú thích, có dấu phẩy\n required String name, String? note, Owner? owner";

const run = ({
  pet = PET,
  save = "required String name, int? age",
  owner = "required String name",
  extra = "",
  ...lists
} = {}) => {
  const dart = model("Pet", pet) + model("Owner", owner) + model("SavePet", save) + extra;
  const { errors } = check({
    spec: parseYaml(SPEC),
    models: parseModels(dart, "pet.dart"),
    apis: parseApis(API, "api.dart"),
    enums: new Set(),
    ...lists,
  });
  return errors.map(([line]) => line);
};

/** Đúng một lỗi, khớp [pattern]. */
const assertOnly = (errors, pattern) => {
  assert.equal(errors.length, 1, errors.join("\n"));
  assert.match(errors[0], pattern);
};

test("model khớp thì không báo", () => assert.deepEqual(run(), []));

test("app đọc trường contract không có, kể cả trong model con", () => {
  assertOnly(run({ pet: `${PET}, int? weight` }), /^Pet\.weight: contract không có trường này/);
  assertOnly(run({ owner: "required String name, String? phone" }), /^Owner\.phone: /);
});

test("@JsonKey(name:) dùng tên JSON", () => {
  assert.deepEqual(run({ pet: `${PET}, @JsonKey(name: 'age') int? years` }), []);
  assertOnly(run({ pet: `${PET}, @JsonKey(name: 'old') int? age` }), /JSON "old"/);
});

test("app bắt buộc nhưng contract không bắt buộc hoặc cho phép null", () => {
  assertOnly(run({ pet: `${PET}, required int age` }), /không ghi trong required/);
  assertOnly(run({ pet: PET.replace("String? note", "required String note") }), /cho phép null/);
  assert.deepEqual(run({ pet: `${PET}, @Default(0) int age` }), []);
});

test("app gửi thiếu trường bắt buộc, có thể null, hoặc thừa trường", () => {
  assertOnly(run({ save: "int? age" }), /contract bắt buộc có "name", app không gửi/);
  assertOnly(run({ save: "String? name" }), /app có thể gửi null/);
  assertOnly(run({ save: "required String name, int? size" }), /^SavePet\.size: contract không có/);
});

test("sai kiểu JSON", () => {
  assertOnly(run({ pet: PET.replace("int id", "String id") }), /String \(string\), contract là integer/);
});

test("model không API nào dùng, ngoại lệ không còn cần", () => {
  const extra = model("Cat", "required int id");
  assertOnly(run({ extra }), /^Cat: không API retrofit nào dùng/);
  assert.deepEqual(run({ extra, withoutApi: { Cat: "lý do" } }), []);
  assertOnly(run({ clientOnly: { "Pet.color": "lý do" } }), /xóa khỏi CLIENT_ONLY_FIELDS/);
});

test("trường chỉ dùng trong app phải tự đọc được khi máy chủ không trả", () => {
  const clientOnly = { "Pet.offset": "lý do" };
  assert.deepEqual(run({ pet: `${PET}, @Default(0) int offset`, clientOnly }), []);
  assertOnly(run({ pet: `${PET}, required int offset`, clientOnly }), /^Pet\.offset: contract không có/);
});

test("cú pháp YAML chưa hỗ trợ thì báo lỗi", () => {
  assert.throws(() => parseYaml("a: &x 1"), /chưa hỗ trợ cú pháp/);
  assert.throws(() => parseYaml("a: 1\na: 2"), /trùng khóa/);
});
