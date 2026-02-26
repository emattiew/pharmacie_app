package com.pharmacie.app.dto;

import java.util.List;

public class VenteRequest {

    private Long clientId;
    private List<VenteItemRequest> items;

    public Long getClientId() { return clientId; }
    public void setClientId(Long clientId) { this.clientId = clientId; }

    public List<VenteItemRequest> getItems() { return items; }
    public void setItems(List<VenteItemRequest> items) { this.items = items; }
}