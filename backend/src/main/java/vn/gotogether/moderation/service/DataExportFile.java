package vn.gotogether.moderation.service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.util.HtmlUtils;
import vn.gotogether.moderation.repository.AdminUserRepository;
import vn.gotogether.moderation.repository.DataExportRepository;
import vn.gotogether.users.api.UserAdminApi.UserRecord;

/**
 * Dựng tệp HTML bản sao dữ liệu cá nhân (ADM-24 BR-10): hồ sơ, nhóm, tem, đề xuất, bản ghi đồng ý.
 * Không có ảnh, không có thông tin của thành viên khác. Tệp mở độc lập nên màu, chữ ghi tại chỗ.
 */
@Component
@RequiredArgsConstructor
class DataExportFile {

  private static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");
  private static final DateTimeFormatter DAY = DateTimeFormatter.ofPattern("dd/MM/yyyy");
  private static final DateTimeFormatter TIME =
      DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm").withZone(VN);
  private static final int ALL = Integer.MAX_VALUE;

  private static final String HEAD =
      """
      <!DOCTYPE html>
      <html lang="vi">
      <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Bản sao dữ liệu GoTogether</title>
      <style>
      body { max-width: 860px; margin: 0 auto; padding: 24px 16px; font: 16px/1.5 system-ui, sans-serif; color: #1e2a4a; }
      h1 { font-size: 24px; } h2 { margin-top: 32px; font-size: 19px; }
      p { color: #56607c; }
      .table { overflow-x: auto; }
      table { width: 100%; border-collapse: collapse; }
      th, td { padding: 8px; border-bottom: 1px solid #d9dce5; text-align: left; vertical-align: top; overflow-wrap: break-word; }
      th { font-size: 14px; }
      </style>
      </head>
      <body>
      """;

  private final AdminUserRepository history;
  private final DataExportRepository exports;

  String render(UserRecord u, Instant now) {
    StringBuilder html = new StringBuilder(HEAD);
    html.append("<h1>Bản sao dữ liệu GoTogether</h1>\n<p>Tạo lúc ")
        .append(TIME.format(now))
        .append(" (giờ Việt Nam). Tệp chỉ có dữ liệu của bạn, không có ảnh.</p>\n");

    List<String[]> profile = new ArrayList<>();
    profile.add(row("Mã tài khoản", AdminUserRepository.code(u.id())));
    profile.add(row("Tên hiển thị", u.displayName()));
    profile.add(row("Tên đăng nhập", u.username()));
    profile.add(row("Email", u.email()));
    profile.add(row("Ngày sinh", day(u.birthDate())));
    profile.add(row("Giới tính", gender(u.gender())));
    profile.add(
        row(
            "Thành phố chính",
            u.mainCityId() == null ? null : history.cityName(u.mainCityId()).orElse(null)));
    profile.add(row("Cách đăng nhập", loginMethods(u)));
    profile.add(row("Ngày tham gia", time(u.joinedAt())));
    section(html, "Hồ sơ", new String[] {"Thông tin", "Nội dung"}, profile);

    section(
        html,
        "Nhóm",
        new String[] {"Nhóm", "Thành phố", "Vai trò", "Vào nhóm", "Rời nhóm"},
        history.groups(u.id(), 1, ALL).items().stream()
            .map(
                g ->
                    row(
                        g.groupName(),
                        g.cityName(),
                        "LEADER".equals(g.role()) ? "Trưởng nhóm" : "Thành viên",
                        time(g.joinedAt()),
                        time(g.leftAt())))
            .toList());

    section(
        html,
        "Tem",
        new String[] {"Nhiệm vụ", "Thành phố", "Mùa", "Nhóm", "Nhận lúc", "Trạng thái"},
        history.stamps(u.id(), 1, ALL).items().stream()
            .map(
                s ->
                    row(
                        s.missionTitle(),
                        s.cityName(),
                        s.seasonName(),
                        s.groupName(),
                        time(s.awardedAt()),
                        "REVOKED".equals(s.status()) ? "Bị hủy" : "Đang giữ"))
            .toList());

    section(
        html,
        "Đề xuất nhiệm vụ",
        new String[] {"Tên", "Mô tả", "Thành phố", "Gửi lúc", "Trạng thái"},
        exports.proposals(u.id()).stream()
            .map(
                p ->
                    row(
                        p.title(),
                        p.description(),
                        p.cityName(),
                        time(p.submittedAt()),
                        proposalStatus(p.status())))
            .toList());

    section(
        html,
        "Đồng ý điều khoản",
        new String[] {"Văn bản", "Phiên bản", "Đồng ý lúc", "Đồng ý khi"},
        history.consents(u.id(), 1, ALL).items().stream()
            .map(
                c ->
                    row(
                        "SENSITIVE_DATA".equals(c.documentType())
                            ? "Chính sách dữ liệu nhạy cảm"
                            : "Điều khoản và quyền riêng tư",
                        c.versionNo(),
                        time(c.consentedAt()),
                        "RECONSENT".equals(c.source()) ? "Điều khoản cập nhật" : "Đăng ký"))
            .toList());

    return html.append("</body>\n</html>\n").toString();
  }

  private static void section(
      StringBuilder html, String title, String[] headers, List<String[]> rows) {
    html.append("<h2>").append(title).append("</h2>\n");
    if (rows.isEmpty()) {
      html.append("<p>Chưa có dữ liệu.</p>\n");
      return;
    }
    html.append("<div class=\"table\"><table>\n<tr>")
        .append(cells("th", headers))
        .append("</tr>\n");
    rows.forEach(r -> html.append("<tr>").append(cells("td", r)).append("</tr>\n"));
    html.append("</table></div>\n");
  }

  /** Mọi giá trị đều escape: tên, mô tả do người dùng nhập. */
  private static String cells(String tag, String[] values) {
    return Arrays.stream(values)
        .map(v -> v == null || v.isBlank() ? "—" : HtmlUtils.htmlEscape(v, "UTF-8"))
        .map(v -> "<" + tag + ">" + v + "</" + tag + ">")
        .collect(Collectors.joining());
  }

  private static String[] row(String... values) {
    return values;
  }

  private static String day(LocalDate date) {
    return date == null ? null : DAY.format(date);
  }

  private static String time(Instant at) {
    return at == null ? null : TIME.format(at);
  }

  private static String loginMethods(UserRecord u) {
    return Stream.of(
            u.hasPassword() ? "Mật khẩu" : null,
            u.google() ? "Google" : null,
            u.apple() ? "Apple" : null)
        .filter(Objects::nonNull)
        .collect(Collectors.joining(", "));
  }

  private static String gender(String gender) {
    return switch (gender) {
      case null -> null;
      case "MALE" -> "Nam";
      case "FEMALE" -> "Nữ";
      case "OTHER" -> "Khác";
      default -> "Không muốn tiết lộ";
    };
  }

  private static String proposalStatus(String status) {
    return switch (status) {
      case "NEEDS_INFO" -> "Cần bổ sung";
      case "APPROVED" -> "Đã duyệt";
      case "SCHEDULED" -> "Đã lên lịch";
      case "REJECTED" -> "Từ chối";
      case "WITHDRAWN" -> "Đã rút";
      default -> "Đã gửi";
    };
  }
}
