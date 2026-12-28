package vn.gotogether.stamps.service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.stamps.dto.response.CollectionResponse;
import vn.gotogether.stamps.dto.response.CollectionResponse.CollectionBadge;
import vn.gotogether.stamps.dto.response.CollectionResponse.CollectionCity;
import vn.gotogether.stamps.repository.BadgeRepository;
import vn.gotogether.stamps.repository.BadgeRepository.CityCount;
import vn.gotogether.stamps.service.BadgeService.Metrics;
import vn.gotogether.stamps.service.BadgeService.Progress;

/** APP-26 Bộ sưu tập của tôi. */
@Service
@RequiredArgsConstructor
public class CollectionService {

  private final BadgeService badges;
  private final BadgeRepository repository;
  private final CityApi cities;
  private final GroupApi groups;
  private final PosterService posters;

  // Trao huy hiệu ngay khi mở màn hình để không sót (vd đề xuất vừa được duyệt)
  @Transactional
  public CollectionResponse collection(long userId) {
    badges.evaluate(userId);
    Metrics m = badges.metrics(userId);
    var awarded = repository.awarded(userId);

    List<CollectionBadge> list = new ArrayList<>();
    for (Progress p : badges.visibleProgress(userId, m)) {
      var at = awarded.get(p.badge().id());
      boolean earned = at != null;
      list.add(
          new CollectionBadge(
              p.badge().code(),
              p.badge().name(),
              p.badge().description(),
              earned,
              at,
              earned ? p.target() : Math.min(p.current(), p.target()),
              p.target(),
              p.badge().icon()));
    }
    List<CollectionCity> cityRows = cityRows(userId, m.cities());
    Map<Long, String> names = new LinkedHashMap<>();
    cityRows.forEach(c -> names.put(c.cityId(), c.name()));
    return new CollectionResponse(
        m.totals().stamps(),
        m.totals().rare(),
        m.cities().size(),
        m.approvedProposals(),
        cityRows,
        list,
        posters.openCities(userId, names));
  }

  private List<CollectionCity> cityRows(long userId, List<CityCount> counts) {
    Map<Long, Integer> byCity = new LinkedHashMap<>();
    counts.forEach(c -> byCity.put(c.cityId(), c.stamps()));
    // Thành phố của nhóm đang tham gia hiện cả khi chưa có tem (wireframe: TP. Hồ Chí Minh 0)
    groups.activeGroups(userId).forEach(g -> byCity.putIfAbsent(g.cityId(), 0));
    Map<Long, String> names = new HashMap<>();
    for (CitySummary c : cities.list()) {
      names.put(c.id(), c.name());
    }
    int max = byCity.values().stream().mapToInt(Integer::intValue).max().orElse(0);
    List<CollectionCity> out = new ArrayList<>();
    byCity.forEach(
        (id, n) -> {
          String name = names.get(id);
          if (name != null) {
            // BR-04: thành phố nhiều tem nhất là 100%
            out.add(new CollectionCity(id, name, n, max == 0 ? 0 : Math.round(n * 100f / max)));
          }
        });
    return out;
  }
}
