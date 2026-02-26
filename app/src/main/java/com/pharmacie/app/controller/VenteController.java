package com.pharmacie.app.controller;

import com.pharmacie.app.dto.VenteItemRequest;
import com.pharmacie.app.dto.VenteRequest;
import com.pharmacie.app.model.*;
import com.pharmacie.app.repository.*;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@RestController
@RequestMapping("/api/ventes")
@CrossOrigin(origins = "*")
public class VenteController {

    private final VenteRepository venteRepo;
    private final ClientRepository clientRepo;
    private final MedicamentRepository medicamentRepo;

    public VenteController(
            VenteRepository venteRepo,
            ClientRepository clientRepo,
            MedicamentRepository medicamentRepo
    ) {
        this.venteRepo = venteRepo;
        this.clientRepo = clientRepo;
        this.medicamentRepo = medicamentRepo;
    }

    // =========================
    // CREATE VENTE
    // =========================
    @PostMapping
    public Vente create(@RequestBody VenteRequest request) {

        Client client = clientRepo
                .findById(request.getClientId())
                .orElseThrow(() -> new RuntimeException("Client not found"));

        Vente vente = new Vente();
        vente.setClient(client);
        vente.setDate(LocalDateTime.now());

        List<VenteItem> items = new ArrayList<>();
        double total = 0;

        for (VenteItemRequest r : request.getItems()) {

            Medicament med = medicamentRepo
                    .findById(r.getMedicamentId())
                    .orElseThrow(() -> new RuntimeException("Medicament not found"));

            VenteItem item = new VenteItem();
            item.setMedicament(med);
            item.setQuantite(r.getQuantite());
            item.setPrix(r.getPrix());
            item.setVente(vente);

            total += r.getQuantite() * r.getPrix();
            items.add(item);
        }

        vente.setItems(items);
        vente.setTotal(total);

        return venteRepo.save(vente);
    }

    // =========================
    // READ ALL VENTES
    // =========================
    @GetMapping
    public List<Vente> getAll() {
        return venteRepo.findAll();
    }

    // =========================
    // READ ONE VENTE BY ID
    // =========================
    @GetMapping("/{id}")
    public Vente getById(@PathVariable Long id) {
        return venteRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Vente not found"));
    }

    // =========================
    // UPDATE VENTE (FULL UPDATE)
    // =========================
    @PutMapping("/{id}")
    public Vente update(
            @PathVariable Long id,
            @RequestBody VenteRequest request
    ) {
        Vente vente = venteRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Vente not found"));

        Client client = clientRepo
                .findById(request.getClientId())
                .orElseThrow(() -> new RuntimeException("Client not found"));

        vente.setClient(client);

        // Remove old items
        vente.getItems().clear();

        List<VenteItem> items = new ArrayList<>();
        double total = 0;

        for (VenteItemRequest r : request.getItems()) {

            Medicament med = medicamentRepo
                    .findById(r.getMedicamentId())
                    .orElseThrow(() -> new RuntimeException("Medicament not found"));

            VenteItem item = new VenteItem();
            item.setMedicament(med);
            item.setQuantite(r.getQuantite());
            item.setPrix(r.getPrix());
            item.setVente(vente);

            total += r.getQuantite() * r.getPrix();
            items.add(item);
        }

        vente.setItems(items);
        vente.setTotal(total);

        return venteRepo.save(vente);
    }

    // =========================
    // DELETE VENTE
    // =========================
    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        venteRepo.deleteById(id);
    }
}