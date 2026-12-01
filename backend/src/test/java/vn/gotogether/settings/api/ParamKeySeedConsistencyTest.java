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

  record Seed(String value, String type) {}

  private Map<String, Seed> seeds() throws IOException {
    Map<String, Seed> result = new HashMap<>();
    try (Stream<Path> files = Files.list(SEED_DIR)) {
      for (Path f : files.filter(p -> p.toString().endsWith(".sql")).toList()) {
        String sql = Files.readString(f);
        if (!sql.contains("INSERT INTO system_parameter")) {
          continue;
        }
        Matcher m = ROW.matcher(sql);
        while (m.find()) {
          result.put(m.group(1), new Seed(m.group(2), m.group(3)));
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
