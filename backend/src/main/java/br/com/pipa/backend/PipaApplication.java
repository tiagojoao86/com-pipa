package br.com.pipa.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class PipaApplication {

    public static void main(String[] args) {
        SpringApplication.run(PipaApplication.class, args);
    }
}
