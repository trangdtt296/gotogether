package vn.gotogether.stamps.service;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.response.StampDetailResponse;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.repository.StampRepository.DetailRow;

/** APP-23 Chi tiết tem. */
@Service
@RequiredArgsConstructor
public class StampDetailService {

  private final StampRepository repository;
  private final GroupApi groups;
  private final FileStorage storage;

  @Transactional(readOnly = true)
  public StampDetailResponse detail(long userId, long missionId) {
    DetailRow row = owned(userId, missionId);
    List<Long> all = repository.missionIds(userId, row.cityId());
    int at = all.indexOf(missionId);
    // BR-01, A4: đã rời nhóm (hoặc nhóm giải tán) vẫn xem đủ, chỉ thêm chú thích
    boolean left = groups.activeGroups(userId).stream().noneMatch(g -> g.id() == row.groupId());
    return new StampDetailResponse(
        row.missionId(),
        row.difficulty(),
        row.points(),
        row.weekNo(),
        row.missionTitle(),
        row.place(),
        row.cityName(),
        row.completedAt(),
        row.groupName(),
        left,
        row.photoHidden(),
        at > 0 ? all.get(at - 1) : null,
        at >= 0 && at + 1 < all.size() ? all.get(at + 1) : null,
        row.icon());
  }

  /** BR-02: ảnh chỉ trả cho người có tem. E2: ảnh đã ẩn thì không trả. */
  @Transactional(readOnly = true)
  public String photoKey(long userId, long missionId) {
    DetailRow row = owned(userId, missionId);
    if (row.photoHidden()) {
      throw new NotFoundException("Ảnh đã bị ẩn.");
    }
    return row.photoKey();
  }

  // V-01, E1
  private DetailRow owned(long userId, long missionId) {
    return repository
        .detail(userId, missionId)
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_23_02, HttpStatus.NOT_FOUND));
  }
}
