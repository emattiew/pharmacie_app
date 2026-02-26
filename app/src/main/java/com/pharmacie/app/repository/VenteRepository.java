package com.pharmacie.app.repository;

import com.pharmacie.app.model.Vente;
import org.springframework.data.jpa.repository.JpaRepository;

public interface VenteRepository extends JpaRepository<Vente, Long> {
}