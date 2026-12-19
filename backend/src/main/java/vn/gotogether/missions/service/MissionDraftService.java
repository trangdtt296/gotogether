package vn.gotogether.missions.service;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.api.MissionDraftApi;
import vn.gotogether.missions.repository.MissionEditorRepository;
import vn.gotogether.missions.repository.MissionEditorRepository.Values;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

@Service
@RequiredArgsConstructor
class MissionDraftService implements MissionDraftApi {

  private final MissionEditorRepository missions;
  private final SystemParameterApi params;
  private final Clock clock;

  @Override
  @Transactional
  public long createFromProposal(ProposalDraft d, String actorId) {
    Values values =
        new Values(
            d.title(),
            d.description(),
            d.cityId(),
            d.free() ? "CITY_FREE" : "SINGLE_POINT",
            d.latitude() == null ? null : BigDecimal.valueOf(d.latitude()),
            d.longitude() == null ? null : BigDecimal.valueOf(d.longitude()),
            d.free() ? null : params.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M),
            d.address(),
            d.difficulty() == null ? "EASY" : d.difficulty(),
            "DRAFT");
    long id = missions.insert(values, actorId, Instant.now(clock));
    missions.linkProposal(id, d.proposalId(), d.showProposerName());
    return id;
  }
}
