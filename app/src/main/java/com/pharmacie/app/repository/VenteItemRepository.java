package com.pharmacie.app.repository;

import com.pharmacie.app.model.VenteItem;
import org.springframework.data.jpa.repository.JpaRepository;

public interface VenteItemRepository extends JpaRepository<VenteItem, Long> {
}