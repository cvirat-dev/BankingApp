package com.demo.benachrichtigung_service.security;

import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
public class WsTicketController {

    private final WsTicketService ticketService;

    @GetMapping(value = "/api/ws-ticket", produces = MediaType.APPLICATION_JSON_VALUE)
    public WsTicketResponse ticket() {
        return new WsTicketResponse(ticketService.issue());
    }
}
