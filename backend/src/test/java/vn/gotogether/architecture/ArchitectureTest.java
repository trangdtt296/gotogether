package vn.gotogether.architecture;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import jakarta.persistence.Entity;
import org.junit.jupiter.api.Test;
import org.springframework.web.bind.annotation.RestController;

/** Luật kiến trúc theo docs/conventions/backend.md. */
class ArchitectureTest {

  private static final String[] MODULES = {
    "vn.gotogether.auth..", "vn.gotogether.users..", "vn.gotogether.cities..",
    "vn.gotogether.seasons..", "vn.gotogether.missions..", "vn.gotogether.groups..",
    "vn.gotogether.checkins..", "vn.gotogether.stamps..", "vn.gotogether.leaderboard..",
    "vn.gotogether.proposals..", "vn.gotogether.sponsors..", "vn.gotogether.notifications..",
    "vn.gotogether.moderation..", "vn.gotogether.settings..", "vn.gotogether.payments.."
  };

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
