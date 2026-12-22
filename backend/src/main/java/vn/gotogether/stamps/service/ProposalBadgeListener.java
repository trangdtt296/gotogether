package vn.gotogether.stamps.service;

import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;
import vn.gotogether.proposals.api.ProposalApproved;

/** ADM-07 A1: duyệt đề xuất thì xét huy hiệu "Người dẫn đường" trong cùng giao dịch. */
@Component
@RequiredArgsConstructor
class ProposalBadgeListener {

  private final BadgeService badges;

  @EventListener
  void onApproved(ProposalApproved event) {
    badges.evaluate(event.userId());
  }
}
