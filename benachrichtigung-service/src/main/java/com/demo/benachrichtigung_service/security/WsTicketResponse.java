package com.demo.benachrichtigung_service.security;

import io.swagger.v3.oas.annotations.media.Schema;

/** Einmal-Ticket für den WebSocket-Handshake ({@code /ws?ticket=…}). */
public record WsTicketResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String ticket
) { }
