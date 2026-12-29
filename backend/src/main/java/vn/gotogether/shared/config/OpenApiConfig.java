package vn.gotogether.shared.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Thông tin tài liệu API (Swagger UI chỉ bật ở dev, bản dev trên Render bật bằng SWAGGER_ENABLED).
 */
@Configuration
public class OpenApiConfig {

  @Bean
  OpenAPI gotogetherOpenApi(AppProperties props) {
    return new OpenAPI()
        .info(
            new Info()
                .title("GoTogether API")
                .version(props.version())
                .description("API dùng chung cho app Flutter, Web admin và trang công khai."))
        .components(
            new Components()
                .addSecuritySchemes(
                    "bearer",
                    new SecurityScheme()
                        .type(SecurityScheme.Type.HTTP)
                        .scheme("bearer")
                        .bearerFormat("JWT")))
        .addSecurityItem(new SecurityRequirement().addList("bearer"));
  }
}
