package com.pharmacie.app.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "vente_items")
public class VenteItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "medicament_id")
    private Medicament medicament;

    private int quantite;
    private double prix;

    @ManyToOne
    @JoinColumn(name = "vente_id")
    @JsonIgnore // 🔥 IMPORTANT
    private Vente vente;

    // Getters & Setters
    public Long getId() { return id; }

    public Medicament getMedicament() { return medicament; }
    public void setMedicament(Medicament medicament) { this.medicament = medicament; }

    public int getQuantite() { return quantite; }
    public void setQuantite(int quantite) { this.quantite = quantite; }

    public double getPrix() { return prix; }
    public void setPrix(double prix) { this.prix = prix; }

    public Vente getVente() { return vente; }
    public void setVente(Vente vente) { this.vente = vente; }
}