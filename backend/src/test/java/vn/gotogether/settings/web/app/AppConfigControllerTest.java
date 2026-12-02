package vn.gotogether.settings.web.app;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.settings.service.AppConfigService;

class AppConfigControllerTest {

  private final SystemParameterApi params = mock(SystemParameterApi.class);
  private MockMvc mvc;

  @BeforeEach
  void setUp() {
    when(params.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED)).thenReturn(true);
    when(params.getInstant(ParamKey.APP_MAINTENANCE_END_AT))
        .thenReturn(Optional.of(Instant.parse("2026-12-01T15:00:00Z")));
    when(params.getString(ParamKey.APP_IOS_MIN_VERSION)).thenReturn("1.0.0");
    when(params.getString(ParamKey.APP_IOS_LATEST_VERSION)).thenReturn("1.2.0");
    when(params.getString(ParamKey.APP_IOS_STORE_URL)).thenReturn("https://apps.apple.com/app/x");
    when(params.getString(ParamKey.APP_ANDROID_MIN_VERSION)).thenReturn("1.1.0");
    when(params.getString(ParamKey.APP_ANDROID_LATEST_VERSION)).thenReturn("1.3.0");
    when(params.getString(ParamKey.APP_ANDROID_STORE_URL)).thenReturn("");
    when(params.getInt(ParamKey.SYSTEM_SPLASH_MIN_DISPLAY_MS)).thenReturn(1500);
    when(params.getInt(ParamKey.SYSTEM_SPLASH_MAX_WAIT_MS)).thenReturn(5000);
    when(params.getInt(ParamKey.SYSTEM_CONFIG_REFRESH_MINUTES)).thenReturn(30);
    when(params.getInt(ParamKey.SYSTEM_CONFIG_RESUME_MINUTES)).thenReturn(5);
    mvc =
        MockMvcBuilders.standaloneSetup(new AppConfigController(new AppConfigService(params)))
            .build();
  }

  @Test
  void APP47_BR07_traCauHinhPhienBanCuaDungNenTangIos() throws Exception {
    mvc.perform(get("/public/app-config").param("platform", "IOS"))
        .andExpect(status().isOk())
        .andExpect(header().string("Cache-Control", "no-store"))
        .andExpect(jsonPath("$.maintenance.enabled").value(true))
        .andExpect(jsonPath("$.maintenance.endAt").exists())
        .andExpect(jsonPath("$.version.minVersion").value("1.0.0"))
        .andExpect(jsonPath("$.version.latestVersion").value("1.2.0"))
        .andExpect(jsonPath("$.version.storeUrl").value("https://apps.apple.com/app/x"))
        .andExpect(jsonPath("$.splash.minDisplayMs").value(1500))
        .andExpect(jsonPath("$.configSchedule.refreshMinutes").value(30))
        .andExpect(jsonPath("$.configSchedule.resumeMinutes").value(5));
  }

  @Test
  void APP47_BR07_android_storeUrlTrongThiTraNull() throws Exception {
    mvc.perform(get("/public/app-config").param("platform", "ANDROID"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.version.minVersion").value("1.1.0"))
        .andExpect(jsonPath("$.version.storeUrl").doesNotExist());
  }

  @Test
  void thieuHoacSaiNenTangThi400() throws Exception {
    mvc.perform(get("/public/app-config")).andExpect(status().isBadRequest());
    mvc.perform(get("/public/app-config").param("platform", "WINDOWS"))
        .andExpect(status().isBadRequest());
  }
}
