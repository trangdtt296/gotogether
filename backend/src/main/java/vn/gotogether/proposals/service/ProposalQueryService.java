package vn.gotogether.proposals.service;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import vn.gotogether.proposals.api.ProposalApi;
import vn.gotogether.proposals.dto.response.MyProposalList;
import vn.gotogether.proposals.repository.ProposalRepository;

@Service
@RequiredArgsConstructor
public class ProposalQueryService implements ProposalApi {

  private final JdbcTemplate jdbc;
  private final ProposalRepository repository;

  @Override
  public int countApproved(long userId) {
    // APP-26 BR-02: "Đã duyệt" gồm cả đề xuất đã được xếp lịch thành nhiệm vụ
    Integer n =
        jdbc.queryForObject(
            "SELECT count(*) FROM mission_proposal"
                + " WHERE user_id = ? AND NOT deleted AND status IN ('APPROVED', 'SCHEDULED')",
            Integer.class,
            userId);
    return n == null ? 0 : n;
  }

  /** APP-31 */
  public MyProposalList mine(long userId) {
    return new MyProposalList(countApproved(userId), repository.listMine(userId));
  }
}
