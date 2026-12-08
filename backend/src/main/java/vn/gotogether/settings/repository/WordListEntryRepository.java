package vn.gotogether.settings.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.settings.domain.WordListEntry;

public interface WordListEntryRepository extends JpaRepository<WordListEntry, Long> {

  boolean existsByListTypeAndWord(String listType, String word);

  List<WordListEntry> findByListTypeOrderByWord(String listType);
}
