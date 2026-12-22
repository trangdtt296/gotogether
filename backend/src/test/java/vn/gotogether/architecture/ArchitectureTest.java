package vn.gotogether.architecture;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import jakarta.persistence.Entity;
import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import vn.gotogether.GoTogetherApplication;

/** Luật kiến trúc theo docs/conventions/backend.md. */
class ArchitectureTest {

  /**
   * Mọi module nghiệp vụ (trừ shared), lấy từ Spring Modulith nên thêm module mới không cần sửa.
   */
  private static final String[] MODULES =
      ApplicationModules.of(GoTogetherApplication.class).stream()
          .map(m -> m.getBasePackage().getName())
          .filter(pkg -> !pkg.equals("vn.gotogether.shared"))
          .map(pkg -> pkg + "..")
          .toArray(String[]::new);

  private final JavaClasses classes =
      new ClassFileImporter()
          .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
          .importPackages("vn.gotogether");

  @Test
  void sharedKhongPhuThuocModuleNghiepVu() {
    noClasses()
        .that()
        .resideInAPackage("vn.gotogether.shared..")
        .should()
        .dependOnClassesThat()
        .resideInAnyPackage(MODULES)
        .allowEmptyShould(true)
        .check(classes);
  }

  @Test
  void controllerKhongDungRepositoryHoacEntity() {
    noClasses()
        .that()
        .areAnnotatedWith(RestController.class)
        .should()
        .dependOnClassesThat()
        .resideInAPackage("..repository..")
        .orShould()
        .dependOnClassesThat()
        .areAnnotatedWith(Entity.class)
        .allowEmptyShould(true)
        .check(classes);
  }

  @Test
  void entityChiNamTrongDomain() {
    classes()
        .that()
        .areAnnotatedWith(Entity.class)
        .should()
        .resideInAPackage("..domain..")
        .allowEmptyShould(true)
        .check(classes);
  }

  @Test
  void controllerNamTrongWeb() {
    classes()
        .that()
        .areAnnotatedWith(RestController.class)
        .should()
        .resideInAPackage("..web..")
        .allowEmptyShould(true)
        .check(classes);
  }

  /** Lỗi trả về phải có {@code code}: dùng BusinessException (MSG) hoặc ApiException (ERR_…). */
  @Test
  void khongDungResponseStatusException() {
    noClasses()
        .should()
        .dependOnClassesThat()
        .areAssignableTo(ResponseStatusException.class)
        .because("lỗi không có code; dùng BusinessException hoặc ApiException")
        .check(classes);
  }

  @Test
  void repositoryKhongGoiServiceHoacWeb() {
    noClasses()
        .that()
        .resideInAPackage("..repository..")
        .should()
        .dependOnClassesThat()
        .resideInAnyPackage("..service..", "..web..")
        .allowEmptyShould(true)
        .check(classes);
  }
}
