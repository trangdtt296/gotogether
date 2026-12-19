package vn.gotogether.proposals.service;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.proposals.dto.request.ProposalQueueFilter;
import vn.gotogether.proposals.dto.response.AdminProposalResponse;
import vn.gotogether.proposals.repository.ProposalQueueRepository;
import vn.gotogether.proposals.repository.ProposalQueueRepository.Row;
import vn.gotogether.proposals.repository.ProposalQueueRepository.Title;
import vn.gotogether.shared.web.PageResponse;

/** ADM-06 Hàng chờ đề xuất. */
@Service
@RequiredArgsConstructor
public class ProposalQueueService {

  private static final int PAGE_SIZE_MAX = 100;
  private static final ZoneId VIETNAM = ZoneId.of("Asia/Ho_Chi_Minh");
  private static final String ALL = "ALL";

  private final ProposalQueueRepository repository;

  /**
   * @param status {@code null} là "Đã gửi" (mặc định), {@code ALL} là mọi trạng thái
   * @param from, to ngày gửi theo giờ Việt Nam, tính cả hai đầu
   */
  @Transactional(readOnly = true)
  public PageResponse<AdminProposalResponse> search(
      long adminId,
      String keyword,
      Long cityId,
      String status,
      LocalDate from,
      LocalDate to,
      int page,
      int size) {
    int pageNo = Math.max(page, 1);
    int pageSize = Math.clamp(size, 1, PAGE_SIZE_MAX);
    ProposalQueueFilter filter =
        new ProposalQueueFilter(
            keyword == null || keyword.isBlank() ? null : keyword.strip(),
            cityId,
            ALL.equals(status) ? null : status == null ? "SUBMITTED" : status,
            from == null ? null : from.atStartOfDay(VIETNAM).toInstant(),
            to == null ? null : to.plusDays(1).atStartOfDay(VIETNAM).toInstant());
    long total = repository.count(filter);
    List<Row> rows = repository.search(filter, adminId, pageSize, (long) (pageNo - 1) * pageSize);
    List<Title> titles =
        repository.titles(rows.stream().map(Row::cityId).collect(Collectors.toSet()));
    return new PageResponse<>(
        rows.stream().map(row -> response(row, titles)).toList(),
        pageNo,
        pageSize,
        total,
        (int) ((total + pageSize - 1) / pageSize));
  }

  private static AdminProposalResponse response(Row row, List<Title> titles) {
    boolean duplicate =
        titles.stream()
            .anyMatch(
                t ->
                    t.cityId() == row.cityId()
                        // Không so với chính nó hay nhiệm vụ tạo ra từ nó
                        && (t.proposalId() == null || t.proposalId() != row.id())
                        && TitleSimilarity.similar(t.title(), row.title()));
    return new AdminProposalResponse(
        row.id(),
        row.title(),
        row.cityName(),
        row.senderName(),
        row.sentAt(),
        row.status(),
        row.resubmitCount(),
        duplicate,
        row.viewerName());
  }
}
