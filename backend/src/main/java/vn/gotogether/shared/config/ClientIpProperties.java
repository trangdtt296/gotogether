package vn.gotogether.shared.config;

import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Cách xác định IP thật của người dùng khi chạy sau proxy ({@code ClientIpFilter}).
 *
 * @param edgeProxies dải IP (CIDR) của CDN đứng ngoài cùng, mặc định Cloudflare; trống = không có
 *     CDN
 * @param webProxySecret khóa chung với server web admin; trống = không tin IP do web gửi
 */
@ConfigurationProperties(prefix = "app.client-ip")
public record ClientIpProperties(List<String> edgeProxies, String webProxySecret) {

  public ClientIpProperties {
    edgeProxies =
        edgeProxies == null
            ? List.of()
            : edgeProxies.stream().map(String::strip).filter(s -> !s.isEmpty()).toList();
    webProxySecret = webProxySecret == null ? "" : webProxySecret.strip();
  }

  /** Không in khóa ra log. */
  @Override
  public String toString() {
    return "ClientIpProperties[edgeProxies=" + edgeProxies + ", webProxySecret=***]";
  }
}
