package vn.gotogether.shared.security;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.servlet.HandlerExceptionResolver;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Bảo mật: stateless, JWT do backend tự cấp (HS256). Mặc định mọi API cần đăng nhập; chỉ /public,
 * /auth, health và Swagger (dev) được mở. {@code /app/**} chỉ nhận token người chơi, {@code
 * /admin/**} chỉ nhận token admin (ADM-01 BR-01); quyền theo vai trò kiểm tra ở {@link
 * PermissionInterceptor}.
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

  private static final String[] OPEN_PATHS = {
    ApiPaths.PUBLIC + "/**",
    ApiPaths.AUTH + "/**",
    "/actuator/health/**",
    "/v3/api-docs/**",
    "/v3/api-docs.yaml",
    "/swagger-ui/**",
    "/swagger-ui.html"
  };

  @Bean
  SecurityFilterChain securityFilterChain(
      HttpSecurity http,
      @Qualifier("handlerExceptionResolver") HandlerExceptionResolver exceptionResolver)
      throws Exception {
    // MSG-01-04: phiên đăng nhập hết hạn, app quay về APP-03. Lỗi đi qua GlobalExceptionHandler để
    // body giống mọi lỗi khác (ProblemDetail + code + requestId). Dùng cho cả trường hợp thiếu
    // token lẫn token sai / hết hạn / phiên đã hủy (entry point của resource server).
    AuthenticationEntryPoint sessionExpired =
        (request, response, ex) ->
            exceptionResolver.resolveException(
                request,
                response,
                null,
                new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
    // Token đúng nhưng sai loại tài khoản (token app gọi /admin…): 403 ERR_FORBIDDEN cùng định dạng
    AccessDeniedHandler forbidden =
        (request, response, ex) -> exceptionResolver.resolveException(request, response, null, ex);
    http.csrf(csrf -> csrf.disable())
        .cors(Customizer.withDefaults())
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .authorizeHttpRequests(
            auth ->
                auth.requestMatchers(OPEN_PATHS)
                    .permitAll()
                    .requestMatchers(ApiPaths.APP + "/**")
                    .hasAuthority(AccountType.APP.authority())
                    .requestMatchers(ApiPaths.ADMIN + "/**")
                    .hasAuthority(AccountType.ADMIN.authority())
                    .anyRequest()
                    .authenticated())
        .oauth2ResourceServer(
            o ->
                o.authenticationEntryPoint(sessionExpired)
                    .jwt(j -> j.jwtAuthenticationConverter(jwtAuthenticationConverter())))
        .exceptionHandling(
            e -> e.authenticationEntryPoint(sessionExpired).accessDeniedHandler(forbidden));
    return http.build();
  }

  /** Claim {@code typ} → ACCOUNT_APP / ACCOUNT_ADMIN; claim {@code role} → ROLE_xxx. */
  static JwtAuthenticationConverter jwtAuthenticationConverter() {
    JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
    converter.setJwtGrantedAuthoritiesConverter(SecurityConfig::authorities);
    return converter;
  }

  static Collection<GrantedAuthority> authorities(Jwt jwt) {
    List<GrantedAuthority> result = new ArrayList<>();
    String type = jwt.getClaimAsString(CurrentPrincipal.CLAIM_TYPE);
    if (type != null) {
      result.add(new SimpleGrantedAuthority(AccountType.valueOf(type).authority()));
    }
    String role = jwt.getClaimAsString(CurrentPrincipal.CLAIM_ROLE);
    if (role != null) {
      result.add(new SimpleGrantedAuthority("ROLE_" + role));
    }
    return result;
  }

  /** Băm mật khẩu người chơi và admin (APP-52 BR-08, QĐ-69). */
  @Bean
  PasswordEncoder passwordEncoder() {
    return new PrehashedBCryptPasswordEncoder();
  }

  @Bean
  SecretKey jwtSecretKey(AppProperties props) {
    byte[] bytes = props.jwt().secret().getBytes(StandardCharsets.UTF_8);
    if (bytes.length < 32) {
      throw new IllegalStateException("app.jwt.secret phải dài tối thiểu 32 byte (JWT_SECRET).");
    }
    return new SecretKeySpec(bytes, "HmacSHA256");
  }

  @Bean
  JwtDecoder jwtDecoder(SecretKey jwtSecretKey, ObjectProvider<SessionStatusChecker> checker) {
    NimbusJwtDecoder decoder =
        NimbusJwtDecoder.withSecretKey(jwtSecretKey).macAlgorithm(MacAlgorithm.HS256).build();
    decoder.setJwtValidator(
        new DelegatingOAuth2TokenValidator<>(
            JwtValidators.createDefault(), sessionValidator(checker)));
    return decoder;
  }

  /** Token của phiên đã đăng xuất / bị hủy thì từ chối ngay (APP-03 BR-09, APP-51 BR-05). */
  static OAuth2TokenValidator<Jwt> sessionValidator(ObjectProvider<SessionStatusChecker> checker) {
    OAuth2Error invalid = new OAuth2Error("invalid_token", "Phiên đăng nhập đã kết thúc", null);
    return jwt -> {
      String type = jwt.getClaimAsString(CurrentPrincipal.CLAIM_TYPE);
      Object sid = jwt.getClaim(CurrentPrincipal.CLAIM_SESSION);
      if (type == null || !(sid instanceof Number number)) {
        return OAuth2TokenValidatorResult.failure(invalid);
      }
      SessionStatusChecker c = checker.getIfAvailable();
      if (c != null && !c.isActive(AccountType.valueOf(type), number.longValue())) {
        return OAuth2TokenValidatorResult.failure(invalid);
      }
      return OAuth2TokenValidatorResult.success();
    };
  }

  @Bean
  JwtEncoder jwtEncoder(SecretKey jwtSecretKey) {
    return new NimbusJwtEncoder(new ImmutableSecret<>(jwtSecretKey));
  }

  @Bean
  CorsConfigurationSource corsConfigurationSource(AppProperties props) {
    CorsConfiguration cfg = new CorsConfiguration();
    cfg.setAllowedOrigins(props.cors().allowedOrigins());
    cfg.addAllowedMethod("*");
    cfg.addAllowedHeader("*");
    cfg.addExposedHeader("X-Request-Id");
    cfg.setAllowCredentials(true);
    UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
    source.registerCorsConfiguration("/**", cfg);
    return source;
  }
}
