package vn.gotogether;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

/** Điểm khởi động backend GoTogether – modular monolith (Spring Modulith). */
@SpringBootApplication
@ConfigurationPropertiesScan
public class GoTogetherApplication {

  public static void main(String[] args) {
    SpringApplication.run(GoTogetherApplication.class, args);
  }
}
