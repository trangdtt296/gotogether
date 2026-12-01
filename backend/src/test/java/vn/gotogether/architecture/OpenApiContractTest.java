package vn.gotogether.architecture;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.Set;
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
 * backend đang có. Test so danh sách thao tác (method + đường dẫn) với OpenAPI do springdoc sinh
 * ra; không so tên schema vì contract viết tay được phép gộp / tách schema khác springdoc. Lệch thì
 * chạy backend dev rồi {@code node scripts/gen-api.mjs --fetch}, hoặc sửa tay file contract.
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
