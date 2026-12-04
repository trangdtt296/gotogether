package vn.gotogether.shared.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableAsync;

/**
 * Bật {@code @Async}: việc chậm gọi ra dịch vụ ngoài (email, push) sau khi giao dịch commit chạy
 * trên luồng riêng ({@code applicationTaskExecutor} của Spring Boot, dùng virtual thread vì {@code
 * spring.threads.virtual.enabled=true}).
 */
@Configuration
@EnableAsync
public class AsyncConfig {}
