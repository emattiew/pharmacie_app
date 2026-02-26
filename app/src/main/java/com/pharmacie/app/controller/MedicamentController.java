package com.pharmacie.app.controller;

import com.pharmacie.app.model.Medicament;
import com.pharmacie.app.repository.MedicamentRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/medicaments")
@CrossOrigin(origins = "*")
public class MedicamentController {

    private final MedicamentRepository repo;

    public MedicamentController(MedicamentRepository repo) {
        this.repo = repo;
    }

    // CREATE
    @PostMapping
    public Medicament create(@RequestBody Medicament medicament) {
        return repo.save(medicament);
    }

    // READ ALL
    @GetMapping
    public List<Medicament> getAll() {
        return repo.findAll();
    }

    // UPDATE
    @PutMapping("/{id}")
    public Medicament update(@PathVariable Long id, @RequestBody Medicament data) {
        Medicament m = repo.findById(id).orElseThrow();
        m.setName(data.getName());
        m.setDescription(data.getDescription());
        m.setPrice(data.getPrice());
        m.setImage(data.getImage());
        return repo.save(m);
    }

    // DELETE
    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        repo.deleteById(id);
    }
}
