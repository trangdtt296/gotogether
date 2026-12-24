package vn.gotogether.operations.service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.time.Clock;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import lombok.RequiredArgsConstructor;
import org.dhatim.fastexcel.Workbook;
import org.dhatim.fastexcel.Worksheet;
import org.springframework.stereotype.Component;
import vn.gotogether.operations.dto.DashboardResponse;
import vn.gotogether.operations.dto.DashboardResponse.ActiveWeek;
import vn.gotogether.operations.dto.DashboardResponse.AgeGroup;
import vn.gotogether.operations.dto.DashboardResponse.DashboardCity;
import vn.gotogether.operations.dto.DashboardResponse.DashboardSeason;
import vn.gotogether.operations.dto.DashboardResponse.GoKillMonth;

/** ADM-02 A1: file .xlsx các chỉ số theo bộ lọc đang xem. */
@Component
@RequiredArgsConstructor
public class DashboardExport {

  private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");
  private static final DateTimeFormatter DATE_TIME =
      DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

  private final Clock clock;

  public byte[] xlsx(DashboardResponse d) {
    ByteArrayOutputStream out = new ByteArrayOutputStream();
    try (Workbook book = new Workbook(out, "GoTogether Admin", "1.0")) {
      overview(book.newWorksheet("Tổng quan"), d, clock.getZone());
      Worksheet trend = book.newWorksheet("Nhóm chơi đều theo tháng");
      header(trend, "Tháng", "Nhóm hoạt động", "Nhóm có từ 2 lượt", "Tỷ lệ (%)", "Đạt ngưỡng");
      int r = 1;
      for (GoKillMonth m : d.trend()) {
        row(
            trend,
            r++,
            month(m.month()),
            m.activeGroups(),
            m.achievedGroups(),
            m.ratePercent(),
            m.ratePercent() == null ? null : m.reached() ? "Đạt" : "Chưa đạt");
      }
      Worksheet weeks = book.newWorksheet("Nhóm hoạt động theo tuần");
      header(weeks, "Từ ngày", "Đến ngày", "Số nhóm");
      r = 1;
      for (ActiveWeek w : d.weeks()) {
        row(weeks, r++, DATE.format(w.startDate()), DATE.format(w.endDate()), w.groups());
      }
      Worksheet ages = book.newWorksheet("Độ tuổi và giới tính");
      header(ages, "Độ tuổi", "Nam", "Nữ", "Khác / không nói");
      r = 1;
      for (AgeGroup a : d.ages()) {
        row(ages, r++, a.label(), cell(a.male()), cell(a.female()), cell(a.other()));
      }
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    return out.toByteArray();
  }

  private static void overview(Worksheet s, DashboardResponse d, ZoneId zone) {
    GoKillMonth now = d.trend().getLast();
    header(s, "Chỉ số", "Giá trị");
    int r = 1;
    row(
        s,
        r++,
        "Thành phố",
        d.cities().stream()
            .filter(c -> d.cityId() != null && c.id() == d.cityId())
            .map(DashboardCity::name)
            .findFirst()
            .orElse("Tất cả thành phố"));
    row(
        s,
        r++,
        "Mùa",
        d.seasons().stream()
            .filter(x -> d.seasonId() != null && x.id() == d.seasonId())
            .map(DashboardSeason::name)
            .findFirst()
            .orElse("Tất cả mùa"));
    row(s, r++, "Tháng", month(d.month()));
    row(s, r++, "Tỷ lệ nhóm chơi đều (%)", now.ratePercent());
    row(s, r++, "Ngưỡng tiếp tục (%)", d.targetPercent());
    row(s, r++, "Lượt hoàn thành", d.completions());
    row(s, r++, "Nhóm check-in nhiệm vụ (cặp nhóm – nhiệm vụ)", d.attemptedMissions());
    row(s, r++, "Trong đó đã hoàn thành", d.completedMissions());
    row(s, r++, "Người dùng mới", d.newUsers());
    row(s, r, "Tính lúc", DATE_TIME.format(d.calculatedAt().atZone(zone)));
  }

  /** BR-03: ô dưới 5 người không ghi số thật. */
  private static Object cell(Long users) {
    return users == null ? "Dưới 5" : users;
  }

  /** {@code 2026-12} → {@code 12/2026}. */
  private static String month(String value) {
    return value.substring(5) + "/" + value.substring(0, 4);
  }

  private static void header(Worksheet s, String... titles) {
    for (int c = 0; c < titles.length; c++) {
      s.value(0, c, titles[c]);
      s.width(c, c == 0 ? 44 : 22);
    }
    s.range(0, 0, 0, titles.length - 1).style().bold().set();
  }

  private static void row(Worksheet s, int r, Object... values) {
    for (int c = 0; c < values.length; c++) {
      switch (values[c]) {
        case null -> s.value(r, c, "Chưa có dữ liệu");
        case Number n -> s.value(r, c, n);
        default -> s.value(r, c, values[c].toString());
      }
    }
  }
}
