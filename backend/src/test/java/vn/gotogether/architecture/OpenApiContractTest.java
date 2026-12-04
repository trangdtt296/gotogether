package vn.gotogether.architecture;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import org.yaml.snakeyaml.Yaml;

/**
 * {@code contracts/openapi/gotogether-api.yaml} là nguồn chung cho web và mobile nên phải khớp API
 * backend đang có. Test so với OpenAPI do springdoc sinh ra: (1) danh sách thao tác (method + đường
 * dẫn); (2) tên trường của body request và body response 200 / 201 của từng thao tác, gồm trường
 * lồng và phần tử mảng. Không so tên schema (contract viết tay được phép gộp / tách schema khác
 * springdoc) và không so nullable / required (springdoc không biết hết). Lệch thì chạy backend dev
 * rồi {@code node scripts/gen-api.mjs --fetch}, hoặc sửa tay file contract.
 */
@SpringBootTest
class OpenApiContractTest {

  private static final Set<String> HTTP_METHODS =
      Set.of("get", "put", "post", "delete", "patch", "head", "options");

  @Autowired WebApplicationContext context;

  @Test
  void openApiTrongContractsKhopVoiBackend() throws Exception {
    MockMvc mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    String generated =
        mvc.perform(get("/v3/api-docs.yaml"))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString(StandardCharsets.UTF_8);
    Path contractFile =
        Path.of(System.getProperty("contracts.dir", "../contracts"))
            .resolve("openapi/gotogether-api.yaml");

    Map<String, Object> backend = new Yaml().load(generated);
    Map<String, Object> contract = new Yaml().load(Files.readString(contractFile));

    // expected = backend đang có, actual = contracts
    assertThat(operations(contract))
        .as("Thao tác API trong %s phải khớp backend", contractFile)
        .isEqualTo(operations(backend));
    assertThat(fields(contract))
        .as("Tên trường request / response trong %s phải khớp backend", contractFile)
        .isEqualTo(fields(backend));
  }

  /** Thao tác → đường dẫn trường, vd {@code POST /auth/login 200} → {@code tokens.accessToken}. */
  @SuppressWarnings("unchecked")
  private static Map<String, Set<String>> fields(Map<String, Object> doc) {
    Map<String, Set<String>> result = new TreeMap<>();
    Map<String, Object> paths = (Map<String, Object>) doc.getOrDefault("paths", Map.of());
    paths.forEach(
        (path, item) ->
            ((Map<String, Object>) item)
                .forEach(
                    (method, op) -> {
                      if (!HTTP_METHODS.contains(method)) {
                        return;
                      }
                      String key = method.toUpperCase() + " " + path;
                      Map<String, Object> operation = (Map<String, Object>) op;
                      Object body = operation.get("requestBody");
                      if (body != null) {
                        result.put(key + " request", bodyFields(doc, body));
                      }
                      Map<String, Object> responses =
                          (Map<String, Object>) operation.getOrDefault("responses", Map.of());
                      for (String code : List.of("200", "201")) {
                        Object response = responses.get(code);
                        if (response != null) {
                          Set<String> f = bodyFields(doc, response);
                          if (!f.isEmpty()) {
                            result.put(key + " " + code, f);
                          }
                        }
                      }
                    }));
    return result;
  }

  @SuppressWarnings("unchecked")
  private static Set<String> bodyFields(Map<String, Object> doc, Object bodyOrRef) {
    Map<String, Object> body = resolve(doc, bodyOrRef);
    Set<String> out = new TreeSet<>();
    Map<String, Object> content = (Map<String, Object>) body.getOrDefault("content", Map.of());
    // springdoc có thể ghi */* thay vì application/json: lấy kiểu nội dung đầu tiên
    content.values().stream()
        .findFirst()
        .map(c -> ((Map<String, Object>) c).get("schema"))
        .ifPresent(schema -> collect(doc, schema, "", out, 0));
    return out;
  }

  @SuppressWarnings("unchecked")
  private static void collect(
      Map<String, Object> doc, Object schemaOrRef, String prefix, Set<String> out, int depth) {
    if (schemaOrRef == null || depth > 10) {
      return;
    }
    Map<String, Object> schema = resolve(doc, schemaOrRef);
    // oneOf / anyOf: bỏ nhánh {type: null}, gộp các nhánh còn lại; allOf: gộp
    for (String combinator : List.of("oneOf", "anyOf", "allOf")) {
      if (schema.get(combinator) instanceof List<?> branches) {
        for (Object b : branches) {
          if (!isNullType(resolve(doc, b))) {
            collect(doc, b, prefix, out, depth + 1);
          }
        }
      }
    }
    Object items = schema.get("items");
    if (items != null) {
      collect(doc, items, prefix + "[]", out, depth + 1);
    }
    if (schema.get("properties") instanceof Map<?, ?> props) {
      ((Map<String, Object>) props)
          .forEach(
              (name, child) -> {
                String path = prefix.isEmpty() ? name : prefix + "." + name;
                out.add(path);
                collect(doc, child, path, out, depth + 1);
              });
    }
  }

  private static boolean isNullType(Map<String, Object> schema) {
    return "null".equals(schema.get("type")) && schema.size() == 1;
  }

  @SuppressWarnings("unchecked")
  private static Map<String, Object> resolve(Map<String, Object> doc, Object node) {
    Map<String, Object> map = (Map<String, Object>) node;
    if (!(map.get("$ref") instanceof String ref) || !ref.startsWith("#/")) {
      return map;
    }
    Object cur = doc;
    for (String part : ref.substring(2).split("/")) {
      cur = ((Map<String, Object>) cur).get(part);
    }
    return resolve(doc, cur);
  }

  @SuppressWarnings("unchecked")
  private static Set<String> operations(Map<String, Object> doc) {
    Set<String> result = new TreeSet<>();
    Map<String, Object> paths = (Map<String, Object>) doc.getOrDefault("paths", Map.of());
    paths.forEach(
        (path, item) ->
            ((Map<String, Object>) item)
                .keySet().stream()
                    .filter(HTTP_METHODS::contains)
                    .forEach(m -> result.add(m.toUpperCase() + " " + path)));
    return result;
  }
}
