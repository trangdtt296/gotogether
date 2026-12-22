package vn.gotogether.settings.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;

/**
 * Giá trị mặc định trong {@link ParamKey} phải khớp dữ liệu nền Liquibase của bảng {@code
 * system_parameter} (KAN-17): cùng danh sách khóa, cùng kiểu, cùng giá trị mặc định ADM-22.
 */
class ParamKeySeedConsistencyTest {

  private static final Path SEED_DIR = Path.of("src/main/resources/db/changelog/settings");
  private static final Pattern ROW =
      Pattern.compile("\\('([a-z0-9_.]+)',\\s*'([^']*)',\\s*'([A-Z]+)'");
  private static final Pattern UPDATE_ROW =
      Pattern.compile(
          "UPDATE\\s+system_parameter\\s+SET\\s+param_value\\s*=\\s*'([^']*)'\\s+WHERE\\s+param_key\\s*=\\s*'([a-z0-9_.]+)'",
          Pattern.CASE_INSENSITIVE);
  // Changeset bỏ tham số (vd QĐ-72 bỏ system.splash.*): DELETE ... WHERE param_key IN ('a', 'b')
  private static final Pattern DELETE_ROW =
      Pattern.compile(
          "DELETE\\s+FROM\\s+system_parameter\\s+WHERE\\s+param_key\\s*(?:=|IN)\\s*\\(?([^;)]*)\\)?",
          Pattern.CASE_INSENSITIVE);
  private static final Pattern QUOTED_KEY = Pattern.compile("'([a-z0-9_.]+)'");

  record Seed(String value, String type) {}

  private Map<String, Seed> seeds() throws IOException {
    Map<String, Seed> result = new HashMap<>();
    try (Stream<Path> files = Files.list(SEED_DIR)) {
      for (Path f : files.filter(p -> p.toString().endsWith(".sql")).sorted().toList()) {
        String sql =
            Files.readAllLines(f).stream()
                .filter(l -> !l.stripLeading().startsWith("--"))
                .collect(java.util.stream.Collectors.joining("\n"));
        if (sql.contains("INSERT INTO system_parameter")) {
          Matcher m = ROW.matcher(sql);
          while (m.find()) {
            result.put(m.group(1), new Seed(m.group(2), m.group(3)));
          }
        }
        Matcher u = UPDATE_ROW.matcher(sql);
        while (u.find()) {
          Seed existing = result.get(u.group(2));
          if (existing != null) {
            result.put(u.group(2), new Seed(u.group(1), existing.type()));
          }
        }
        Matcher d = DELETE_ROW.matcher(sql);
        while (d.find()) {
          Matcher k = QUOTED_KEY.matcher(d.group(1));
          while (k.find()) {
            result.remove(k.group(1));
          }
        }
      }
    }
    return result;
  }

  @Test
  void moiThamSoTrongEnumDeuCoDuLieuNenCungKieuVaMacDinh() throws IOException {
    Map<String, Seed> seeds = seeds();
    for (ParamKey k : ParamKey.values()) {
      assertThat(seeds).as("dữ liệu nền có %s", k.key()).containsKey(k.key());
      assertThat(seeds.get(k.key()).type()).as("kiểu %s", k.key()).isEqualTo(k.type().name());
      assertThat(seeds.get(k.key()).value()).as("mặc định %s", k.key()).isEqualTo(k.defaultValue());
    }
  }

  @Test
  void moiDongDuLieuNenDeuCoTrongEnum() throws IOException {
    for (String key : seeds().keySet()) {
      assertThat(ParamKey.fromKey(key)).as("ParamKey có %s", key).isPresent();
    }
  }
}
