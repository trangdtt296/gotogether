package vn.gotogether.settings.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

/** Từ cấm / tên đăng nhập dành riêng (ADM-22). Chỉ ánh xạ các cột cần đọc. */
@Getter
@Setter
@Entity
@Table(name = "word_list_entry")
public class WordListEntry {

  public static final String RESERVED_USERNAME = "RESERVED_USERNAME";

  public static final String BANNED_WORD = "BANNED_WORD";

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "list_type", nullable = false, length = 30)
  private String listType;

  @Column(name = "word", nullable = false, length = 100)
  private String word;
}
