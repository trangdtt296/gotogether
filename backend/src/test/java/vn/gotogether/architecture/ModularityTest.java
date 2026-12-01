package vn.gotogether.architecture;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;
import org.springframework.modulith.docs.Documenter;
import vn.gotogether.GoTogetherApplication;

/** Kiểm tra ranh giới module (Spring Modulith): module chỉ gọi nhau qua package api. */
class ModularityTest {

  private final ApplicationModules modules = ApplicationModules.of(GoTogetherApplication.class);

  @Test
  void ranhGioiModuleHopLe() {
    modules.verify();
  }

  @Test
  void sinhTaiLieuModule() {
    // Sinh sơ đồ module vào build/spring-modulith-docs
    new Documenter(modules).writeModulesAsPlantUml().writeIndividualModulesAsPlantUml();
  }
}
