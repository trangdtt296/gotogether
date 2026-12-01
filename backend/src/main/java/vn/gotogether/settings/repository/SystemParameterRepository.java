package vn.gotogether.settings.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.settings.domain.SystemParameter;

public interface SystemParameterRepository extends JpaRepository<SystemParameter, String> {}
