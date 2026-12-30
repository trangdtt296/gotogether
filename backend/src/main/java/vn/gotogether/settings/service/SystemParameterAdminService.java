package vn.gotogether.settings.service;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.function.Function;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.settings.domain.SystemParameter;
import vn.gotogether.settings.domain.WordListEntry;
import vn.gotogether.settings.dto.request.UpdateSystemParametersRequest;
import vn.gotogether.settings.dto.response.SystemParametersResponse;
import vn.gotogether.settings.repository.SystemParameterRepository;
import vn.gotogether.settings.repository.WordListEntryRepository;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;

/** ADM-22 Tham số hệ thống: xem, sửa; mọi thay đổi ghi nhật ký cũ → mới (BR-01, NFR-08). */
@Service
@RequiredArgsConstructor
@Transactional
public class SystemParameterAdminService {

  static final String ACTION_UPDATE = "SYSTEM_PARAMETER_UPDATE";
  static final String ACTION_WORD_LIST = "WORD_LIST_UPDATE";
  private static final String TARGET_PARAMETER = "SYSTEM_PARAMETER";
  private static final String TARGET_WORD_LIST = "WORD_LIST";

  /** APP-47 BR-07: chính.phụ.vá, mỗi phần là số nguyên. */
  private static final Pattern VERSION = Pattern.compile("\\d{1,6}\\.\\d{1,6}\\.\\d{1,6}");

  private static final Pattern URL = Pattern.compile("https?://\\S+");

  private final SystemParameterRepository parameters;
  private final WordListEntryRepository words;
  private final SystemParameterApi cache;
  private final AdminAuditLogger audit;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  @Transactional(readOnly = true)
  public SystemParametersResponse get() {
    Map<String, SystemParameter> rows = rows();
    // Theo thứ tự khai báo ở ParamKey; bỏ qua khóa không còn dùng
    List<SystemParametersResponse.Parameter> items =
        Arrays.stream(ParamKey.values())
            .filter(k -> rows.containsKey(k.key()))
            .map(k -> toItem(k, rows.get(k.key())))
            .toList();
    return new SystemParametersResponse(
        items, wordsOf(WordListEntry.RESERVED_USERNAME), wordsOf(WordListEntry.BANNED_WORD));
  }

  public SystemParametersResponse update(UpdateSystemParametersRequest body, Actor actor) {
    Map<String, SystemParameter> rows = rows();
    Set<ParamKey> changed = EnumSet.noneOf(ParamKey.class);
    for (var change : body.changes()) {
      ParamKey key =
          ParamKey.fromKey(change.key())
              .filter(k -> rows.containsKey(k.key()))
              .orElseThrow(() -> new ApiException(ErrorCode.VALIDATION, "Tham số không tồn tại."));
      SystemParameter row = rows.get(key.key());
      String value = check(key, row, change.value().strip());
      String old = row.getParamValue();
      if (old.equals(value)) {
        continue;
      }
      changed.add(key);
      row.setParamValue(value);
      row.setUpdatedAt(clock.instant());
      row.setUpdatedBy(actor.accountId());
      audit.logChange(
          actor.accountId(),
          actor.role(),
          actor.ipAddress(),
          ACTION_UPDATE,
          TARGET_PARAMETER,
          key.key(),
          display(old),
          display(value),
          null);
    }
    checkVersions(rows, ParamKey.APP_IOS_MIN_VERSION, ParamKey.APP_IOS_LATEST_VERSION, "iOS");
    checkVersions(
        rows, ParamKey.APP_ANDROID_MIN_VERSION, ParamKey.APP_ANDROID_LATEST_VERSION, "Android");
    checkLimits(rows, changed);
    replaceWords(WordListEntry.RESERVED_USERNAME, body.reservedUsernames(), actor);
    replaceWords(WordListEntry.BANNED_WORD, body.bannedWords(), actor);
    parameters.flush();
    // Giá trị mới áp dụng cho lệnh gọi kế tiếp: bỏ cache sau khi đã commit
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCommit() {
            cache.evictCache();
          }
        });
    return get();
  }

  private Map<String, SystemParameter> rows() {
    return parameters.findAll().stream()
        .collect(Collectors.toMap(SystemParameter::getParamKey, Function.identity()));
  }

  private static SystemParametersResponse.Parameter toItem(ParamKey key, SystemParameter row) {
    Optional<ParamLimit> limit = ParamLimit.of(key);
    return new SystemParametersResponse.Parameter(
        key.key(),
        row.getGroupCode(),
        row.getDescription(),
        key.type(),
        row.getParamValue(),
        key.defaultValue(),
        row.getMinValue(),
        row.getMaxValue(),
        limit.map(l -> l.limit().key()).orElse(null),
        limit.map(ParamLimit::strict).orElse(null));
  }

  /** V-01: kiểm tra theo kiểu giá trị, trả giá trị đã chuẩn hóa. */
  private static String check(ParamKey key, SystemParameter row, String value) {
    return switch (key.type()) {
      case INT -> checkInt(row, value);
      case BOOLEAN -> {
        if (!value.equals("true") && !value.equals("false")) {
          throw invalid("Giá trị phải là true hoặc false.");
        }
        yield value;
      }
      case TIMESTAMP -> {
        if (!value.isEmpty()) {
          try {
            OffsetDateTime.parse(value);
          } catch (DateTimeParseException e) {
            throw invalid("Thời điểm không đúng định dạng.");
          }
        }
        yield value;
      }
      case STRING -> checkString(key, value);
    };
  }

  private static String checkInt(SystemParameter row, String value) {
    int min = row.getMinValue() == null ? 0 : row.getMinValue();
    int max = row.getMaxValue() == null ? Integer.MAX_VALUE : row.getMaxValue();
    try {
      int number = Integer.parseInt(value);
      if (number >= min && number <= max) {
        return String.valueOf(number);
      }
    } catch (NumberFormatException e) {
      // rơi xuống MSG-A22-02
    }
    throw new BusinessException(MsgCode.MSG_A22_02, HttpStatus.UNPROCESSABLE_CONTENT)
        .param("min", min)
        .param("max", max);
  }

  private static String checkString(ParamKey key, String value) {
    boolean storeUrl = key == ParamKey.APP_IOS_STORE_URL || key == ParamKey.APP_ANDROID_STORE_URL;
    if (storeUrl) {
      if (!value.isEmpty() && !URL.matcher(value).matches()) {
        throw rejected(MsgCode.MSG_A22_06);
      }
    } else if (!VERSION.matcher(value).matches()) {
      throw rejected(MsgCode.MSG_A22_05);
    }
    return value;
  }

  /** BR-04: phiên bản tối thiểu không lớn hơn phiên bản mới nhất của cùng nền tảng. */
  private static void checkVersions(
      Map<String, SystemParameter> rows, ParamKey minKey, ParamKey latestKey, String platform) {
    SystemParameter min = rows.get(minKey.key());
    SystemParameter latest = rows.get(latestKey.key());
    if (min != null
        && latest != null
        && compareVersions(min.getParamValue(), latest.getParamValue()) > 0) {
      throw rejected(MsgCode.MSG_A22_07).param("nền tảng", platform);
    }
  }

  /**
   * BR-05, BR-08: hai tham số liên quan phải khớp nhau. Chỉ xét cặp có tham số vừa đổi, để giá trị
   * cũ đang lệch không chặn việc lưu tham số khác (vd bật bảo trì).
   */
  private static void checkLimits(Map<String, SystemParameter> rows, Set<ParamKey> changed) {
    for (ParamLimit rule : ParamLimit.ALL) {
      SystemParameter row = rows.get(rule.key().key());
      SystemParameter limit = rows.get(rule.limit().key());
      boolean touched = changed.contains(rule.key()) || changed.contains(rule.limit());
      if (!touched || row == null || limit == null) {
        continue;
      }
      if (!rule.allows(
          Integer.parseInt(row.getParamValue()), Integer.parseInt(limit.getParamValue()))) {
        throw rejected(rule.strict() ? MsgCode.MSG_A22_11 : MsgCode.MSG_A22_08)
            .param("tham số", label(row))
            .param("giới hạn", label(limit))
            .param("max", limit.getParamValue());
      }
    }
  }

  /** Tên tham số để hiển thị: bỏ chú thích mã SRS, đơn vị, tên biến trong mô tả. */
  private static String label(SystemParameter row) {
    return row.getDescription().replaceAll("\\s*(\\([^)]*(APP|ADM|MSG)-[^)]*\\)|\\{[^}]*\\})", "");
  }

  /** APP-47 BR-07: so sánh từng phần như số nguyên. */
  static int compareVersions(String a, String b) {
    int[] left = Arrays.stream(a.split("\\.")).mapToInt(Integer::parseInt).toArray();
    int[] right = Arrays.stream(b.split("\\.")).mapToInt(Integer::parseInt).toArray();
    return Arrays.compare(left, right);
  }

  private List<String> wordsOf(String listType) {
    return words.findByListTypeOrderByWord(listType).stream().map(WordListEntry::getWord).toList();
  }

  private void replaceWords(String listType, List<String> requested, Actor actor) {
    if (requested == null) {
      return;
    }
    Set<String> next =
        requested.stream()
            .map(w -> w.strip().toLowerCase(Locale.ROOT))
            .filter(w -> !w.isEmpty())
            .collect(Collectors.toCollection(LinkedHashSet::new));
    List<WordListEntry> current = words.findByListTypeOrderByWord(listType);
    Set<String> existing = current.stream().map(WordListEntry::getWord).collect(Collectors.toSet());
    List<WordListEntry> removed =
        current.stream().filter(e -> !next.contains(e.getWord())).toList();
    List<String> added = next.stream().filter(w -> !existing.contains(w)).toList();
    if (removed.isEmpty() && added.isEmpty()) {
      return;
    }
    words.deleteAll(removed);
    List<WordListEntry> entries = new ArrayList<>();
    for (String word : added) {
      WordListEntry entry = new WordListEntry();
      entry.setListType(listType);
      entry.setWord(word);
      entries.add(entry);
    }
    words.saveAll(entries);
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_WORD_LIST,
        TARGET_WORD_LIST,
        listType,
        removed.isEmpty()
            ? null
            : removed.stream().map(WordListEntry::getWord).collect(Collectors.joining(", ")),
        added.isEmpty() ? null : String.join(", ", added),
        null);
  }

  private static String display(String value) {
    return value.isEmpty() ? "(trống)" : value;
  }

  private static BusinessException rejected(MsgCode code) {
    return new BusinessException(code, HttpStatus.UNPROCESSABLE_CONTENT);
  }

  private static ApiException invalid(String detail) {
    return new ApiException(ErrorCode.VALIDATION, detail);
  }
}
