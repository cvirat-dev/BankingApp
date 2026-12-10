package com.demo.kontoservice.security;

import io.swagger.v3.oas.annotations.media.Schema;

/** Angemeldeter Benutzer, dient dem Frontend zur Prüfung der Login-Daten. */
public record MeResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String username
) { }
