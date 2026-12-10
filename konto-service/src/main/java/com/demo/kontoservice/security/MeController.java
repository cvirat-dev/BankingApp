package com.demo.kontoservice.security;

import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class MeController {

    @GetMapping(value = "/api/me", produces = MediaType.APPLICATION_JSON_VALUE)
    public MeResponse me(Authentication authentication) {
        return new MeResponse(authentication.getName());
    }

}
