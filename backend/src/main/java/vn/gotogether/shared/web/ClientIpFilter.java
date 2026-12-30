package vn.gotogether.shared.web;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletRequestWrapper;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.InetAddress;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.security.web.util.matcher.IpAddressMatcher;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import vn.gotogether.shared.config.ClientIpProperties;

/**
 * Để {@code request.getRemoteAddr()} là IP thật của người dùng, dùng cho nhật ký (ADM-25) và giới
 * hạn theo IP (APP-03 BR-13, APP-04 BR-03).
 *
 * <p>Tomcat ({@code forward-headers-strategy: native}) đã bỏ qua proxy mạng nội bộ. Phần còn lại:
 *
 * <ul>
 *   <li>App → CDN → backend: Tomcat dừng ở IP của CDN, lấy địa chỉ đứng ngay trước nó. Chỉ bỏ qua
 *       <b>một</b> chặng CDN: người dùng VPN của Cloudflare (WARP) cũng có IP thuộc dải này, bỏ qua
 *       tiếp thì họ tự điền được IP giả.
 *   <li>Trình duyệt → web admin → backend: server web gửi IP người dùng trong {@link
 *       #FORWARDED_FOR} kèm khóa chung {@link #SECRET}. Khóa sai hoặc thiếu thì không tin.
 * </ul>
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 1)
public class ClientIpFilter extends OncePerRequestFilter {

  /** Chuỗi {@code X-Forwarded-For} mà server web admin nhận được. */
  public static final String FORWARDED_FOR = "X-GT-Forwarded-For";

  public static final String SECRET = "X-GT-Proxy-Secret";

  private static final Logger log = LoggerFactory.getLogger(ClientIpFilter.class);
  private static final Duration WARN_EVERY = Duration.ofHours(1);
  private static final List<IpAddressMatcher> PRIVATE =
      matchers(
          "10.0.0.0/8",
          "172.16.0.0/12",
          "192.168.0.0/16",
          "100.64.0.0/10",
          "127.0.0.0/8",
          "169.254.0.0/16",
          "::1/128",
          "fc00::/7",
          "fe80::/10");

  private final List<IpAddressMatcher> edgeProxies;
  private final byte[] secret;
  private final Clock clock;
  private final AtomicReference<Instant> lastWarning = new AtomicReference<>(Instant.MIN);

  public ClientIpFilter(ClientIpProperties config, Environment environment, Clock clock) {
    this.edgeProxies = matchers(config.edgeProxies().toArray(String[]::new));
    this.secret = config.webProxySecret().getBytes(StandardCharsets.UTF_8);
    this.clock = clock;
    if (secret.length == 0 && environment.acceptsProfiles(Profiles.of("prod"))) {
      log.warn(
          "Chưa đặt WEB_PROXY_SECRET: nhật ký ghi IP của server web admin thay cho IP người dùng.");
    }
  }

  @Override
  protected void doFilterInternal(
      HttpServletRequest request, HttpServletResponse response, FilterChain chain)
      throws ServletException, IOException {
    String original = request.getRemoteAddr();
    String clientIp = resolve(request, original);
    chain.doFilter(
        clientIp.equals(original) ? request : new ClientIpRequest(request, clientIp), response);
  }

  private String resolve(HttpServletRequest request, String remoteAddr) {
    if (request.getHeader(FORWARDED_FOR) != null) {
      if (hasValidSecret(request)) {
        String fromWeb = lastClient(addresses(request, FORWARDED_FOR));
        if (fromWeb != null) {
          return fromWeb;
        }
      } else {
        warnUntrustedWeb();
      }
    }
    if (!matches(edgeProxies, remoteAddr)) {
      return remoteAddr;
    }
    // Tomcat đã bỏ các chặng nó xử lý, X-Forwarded-For còn lại các địa chỉ đứng trước CDN
    List<String> chain = addresses(request, "X-Forwarded-For");
    chain.add(remoteAddr);
    String client = lastClient(chain);
    return client == null ? remoteAddr : client;
  }

  /** Đi từ phải sang trái: bỏ mạng nội bộ và tối đa một chặng CDN. Gặp giá trị lạ thì dừng. */
  private String lastClient(List<String> chain) {
    String edge = null;
    for (String address : chain.reversed()) {
      if (!isIp(address)) {
        break;
      }
      if (matches(PRIVATE, address)) {
        continue;
      }
      if (edge == null && matches(edgeProxies, address)) {
        edge = address;
        continue;
      }
      return address;
    }
    return edge;
  }

  private boolean hasValidSecret(HttpServletRequest request) {
    String sent = request.getHeader(SECRET);
    return secret.length > 0
        && sent != null
        && MessageDigest.isEqual(secret, sent.strip().getBytes(StandardCharsets.UTF_8));
  }

  /** Mỗi giờ tối đa một dòng: header này ai cũng gửi được, không để làm đầy log. */
  private void warnUntrustedWeb() {
    Instant now = clock.instant();
    Instant last = lastWarning.get();
    if (last.isAfter(now.minus(WARN_EVERY)) || !lastWarning.compareAndSet(last, now)) {
      return;
    }
    log.warn(
        "Không tin IP do web admin gửi: WEB_PROXY_SECRET ở backend và web chưa đặt hoặc khác nhau.");
  }

  private static List<String> addresses(HttpServletRequest request, String header) {
    return new ArrayList<>(
        Collections.list(request.getHeaders(header)).stream()
            .flatMap(v -> Stream.of(v.split(",")))
            .map(String::strip)
            .filter(s -> !s.isEmpty())
            .toList());
  }

  private static boolean isIp(String value) {
    if (!value.matches("[0-9a-fA-F.:]{2,45}")) {
      return false;
    }
    try {
      InetAddress.ofLiteral(value);
      return true;
    } catch (IllegalArgumentException e) {
      return false;
    }
  }

  private static boolean matches(List<IpAddressMatcher> ranges, String address) {
    return isIp(address) && ranges.stream().anyMatch(r -> r.matches(address));
  }

  private static List<IpAddressMatcher> matchers(String... ranges) {
    return Stream.of(ranges).map(IpAddressMatcher::new).toList();
  }

  private static final class ClientIpRequest extends HttpServletRequestWrapper {
    private final String clientIp;

    ClientIpRequest(HttpServletRequest request, String clientIp) {
      super(request);
      this.clientIp = clientIp;
    }

    @Override
    public String getRemoteAddr() {
      return clientIp;
    }

    @Override
    public String getRemoteHost() {
      return clientIp;
    }
  }
}
