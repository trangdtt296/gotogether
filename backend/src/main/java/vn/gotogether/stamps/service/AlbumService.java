package vn.gotogether.stamps.service;

import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import javax.imageio.ImageIO;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.response.AlbumResponse;
import vn.gotogether.stamps.dto.response.AlbumResponse.AlbumOption;
import vn.gotogether.stamps.dto.response.AlbumResponse.AlbumPhoto;
import vn.gotogether.stamps.dto.response.AlbumResponse.AlbumWeek;
import vn.gotogether.stamps.repository.AlbumRepository;
import vn.gotogether.stamps.repository.AlbumRepository.PhotoRow;
import vn.gotogether.stamps.repository.StampRepository;

/** APP-24 Album ảnh nhóm. */
@Service
@RequiredArgsConstructor
public class AlbumService {

  /** Cạnh rộng của ảnh thu nhỏ; lưới 3 cột nên đủ nét cho màn hình 3x. */
  private static final int THUMB_WIDTH = 360;

  /** Ảnh trả về cho app. */
  public record PhotoContent(byte[] bytes, String contentType) {}

  private final AlbumRepository repository;
  private final StampRepository stamps;
  private final GroupApi groups;
  private final FileStorage storage;
  private final Clock clock;

  /**
   * @param seasonId {@code null} hoặc không thuộc thành phố của nhóm thì lấy mùa đang diễn ra
   */
  @Transactional(readOnly = true)
  public AlbumResponse album(long userId, long groupId, Long seasonId) {
    ActiveGroup group = member(userId, groupId);
    Long running = stamps.runningSeason(group.cityId(), Instant.now(clock)).orElse(null);
    var seasons = repository.seasons(groupId, group.cityId(), running);
    Long season =
        Optional.ofNullable(seasonId)
            .filter(id -> seasons.stream().anyMatch(s -> s.id() == id))
            .or(() -> Optional.ofNullable(running))
            .or(() -> seasons.stream().map(AlbumRepository.SeasonRow::id).findFirst())
            .orElse(null);

    List<AlbumWeek> weeks = new ArrayList<>();
    int count = 0;
    if (season != null) {
      List<AlbumPhoto> current = new ArrayList<>();
      int weekNo = -1;
      for (PhotoRow p : repository.photos(userId, groupId, season)) {
        if (p.weekNo() != weekNo && !current.isEmpty()) {
          weeks.add(new AlbumWeek(weekNo, List.copyOf(current)));
          current.clear();
        }
        weekNo = p.weekNo();
        current.add(
            new AlbumPhoto(
                p.completionId(), p.missionId(), p.difficulty(), p.completedAt(), p.hasStamp()));
        count++;
      }
      if (!current.isEmpty()) {
        weeks.add(new AlbumWeek(weekNo, List.copyOf(current)));
      }
    }
    return new AlbumResponse(
        group.id(),
        group.name(),
        season,
        seasons.stream().map(s -> new AlbumOption(s.id(), s.name())).toList(),
        count,
        weeks);
  }

  /**
   * Ảnh kép là ảnh riêng tư (NFR-06): chỉ thành viên hiện tại của nhóm xem được (BR-04); ảnh bị ẩn
   * không trả (BR-01).
   *
   * @param thumb {@code true} trả ảnh thu nhỏ cho lưới (NFR riêng); ảnh không đọc được (HEIC) thì
   *     trả ảnh gốc
   */
  @Transactional(readOnly = true)
  public PhotoContent photo(long userId, long groupId, long completionId, boolean thumb) {
    member(userId, groupId);
    String key =
        repository
            .photoKey(groupId, completionId)
            .orElseThrow(() -> new NotFoundException("Ảnh không có trong album."));
    return content(key, thumb);
  }

  /** Đọc ảnh theo khóa lưu trữ; dùng chung với poster (APP-25). */
  PhotoContent content(String key, boolean thumb) {
    byte[] original;
    try (InputStream in = storage.read(key)) {
      original = in.readAllBytes();
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    if (thumb) {
      Optional<byte[]> small = thumbnail(original);
      if (small.isPresent()) {
        return new PhotoContent(small.get(), "image/jpeg");
      }
    }
    return new PhotoContent(original, contentType(key));
  }

  // APP-24 V-01, E2, BR-04: đã rời nhóm hoặc nhóm giải tán
  private ActiveGroup member(long userId, long groupId) {
    return groups.activeGroups(userId).stream()
        .filter(g -> g.id() == groupId)
        .findFirst()
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_15_01, HttpStatus.NOT_FOUND));
  }

  private static Optional<byte[]> thumbnail(byte[] original) {
    try {
      BufferedImage source = ImageIO.read(new java.io.ByteArrayInputStream(original));
      if (source == null) {
        return Optional.empty();
      }
      int width = Math.min(THUMB_WIDTH, source.getWidth());
      int height = Math.max(1, Math.round((float) source.getHeight() * width / source.getWidth()));
      BufferedImage out = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
      Graphics2D g = out.createGraphics();
      try {
        g.setRenderingHint(
            RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        g.drawImage(source, 0, 0, width, height, null);
      } finally {
        g.dispose();
      }
      ByteArrayOutputStream bytes = new ByteArrayOutputStream();
      return ImageIO.write(out, "jpg", bytes) ? Optional.of(bytes.toByteArray()) : Optional.empty();
    } catch (IOException | RuntimeException e) {
      return Optional.empty();
    }
  }

  private static String contentType(String key) {
    return key.endsWith(".png") ? "image/png" : key.endsWith(".heic") ? "image/heic" : "image/jpeg";
  }
}
