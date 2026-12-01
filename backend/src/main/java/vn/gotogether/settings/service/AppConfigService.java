package vn.gotogether.settings.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.settings.domain.ClientPlatform;
import vn.gotogether.settings.dto.response.AppConfigResponse;

/** Gom các tham số ADM-22 mà app cần lúc khởi động và định kỳ (APP-01 BR-11, APP-47). */
@Service
@RequiredArgsConstructor
public class AppConfigService {

  private final SystemParameterApi params;

  public AppConfigResponse get(ClientPlatform platform) {
    boolean ios = platform == ClientPlatform.IOS;
    return new AppConfigResponse(
        new AppConfigResponse.Maintenance(
            params.getBoolean(ParamKey.APP_MAINTENANCE_ENABLED),
            params.getInstant(ParamKey.APP_MAINTENANCE_END_AT).orElse(null)),
        new AppConfigResponse.Version(
            params.getString(ios ? ParamKey.APP_IOS_MIN_VERSION : ParamKey.APP_ANDROID_MIN_VERSION),
            params.getString(
                ios ? ParamKey.APP_IOS_LATEST_VERSION : ParamKey.APP_ANDROID_LATEST_VERSION),
            blankToNull(
                params.getString(
                    ios ? ParamKey.APP_IOS_STORE_URL : ParamKey.APP_ANDROID_STORE_URL))),
        new AppConfigResponse.Splash(
            params.getInt(ParamKey.SYSTEM_SPLASH_MIN_DISPLAY_MS),
            params.getInt(ParamKey.SYSTEM_SPLASH_MAX_WAIT_MS)),
        new AppConfigResponse.ConfigSchedule(
            params.getInt(ParamKey.SYSTEM_CONFIG_REFRESH_MINUTES),
            params.getInt(ParamKey.SYSTEM_CONFIG_RESUME_MINUTES)));
  }

  private static String blankToNull(String s) {
    return s == null || s.isBlank() ? null : s;
  }
}
