package vn.gotogether.settings.service;

import java.util.Locale;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.domain.WordListEntry;
import vn.gotogether.settings.repository.WordListEntryRepository;

/** Cài đặt {@link BannedWordApi}: đối chiếu theo từ nguyên vẹn, không phân biệt hoa thường. */
@Service
@RequiredArgsConstructor
class WordFilterService implements BannedWordApi {

  private final WordListEntryRepository words;

  @Override
  @Transactional(readOnly = true)
  public boolean containsBannedWord(String text) {
    if (text == null || text.isBlank()) {
      return false;
    }
    String lower = text.toLowerCase(Locale.ROOT);
    return words.findByListTypeOrderByWord(WordListEntry.BANNED_WORD).stream()
        .map(w -> w.getWord().trim().toLowerCase(Locale.ROOT))
        .filter(w -> !w.isEmpty())
        .anyMatch(
            w ->
                Pattern.compile("(?<![\\p{L}\\p{N}])" + Pattern.quote(w) + "(?![\\p{L}\\p{N}])")
                    .matcher(lower)
                    .find());
  }
}
