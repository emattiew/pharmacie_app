package com.pharmacie.app.dto;

public class VenteItemRequest {

    private Long medicamentId;
    private int quantite;
    private double prix;

    public Long getMedicamentId() { return medicamentId; }
    public void setMedicamentId(Long medicamentId) {
        this.medicamentId = medicamentId;
    }

    public int getQuantite() { return quantite; }
    public void setQuantite(int quantite) { this.quantite = quantite; }

    public double getPrix() { return prix; }
    public void setPrix(double prix) { this.prix = prix; }
}