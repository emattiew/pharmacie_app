package com.pharmacie.app.controller;

import com.pharmacie.app.model.Client;
import com.pharmacie.app.repository.ClientRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/clients")
@CrossOrigin(origins = "*")
public class ClientController {

    private final ClientRepository repo;

    public ClientController(ClientRepository repo) {
        this.repo = repo;
    }

    // CREATE
    @PostMapping
    public Client create(@RequestBody Client client) {
        return repo.save(client);
    }

    // READ ALL
    @GetMapping
    public List<Client> getAll() {
        return repo.findAll();
    }

    // UPDATE
    @PutMapping("/{id}")
    public Client update(@PathVariable Long id, @RequestBody Client data) {
        Client client = repo.findById(id).orElseThrow();
        client.setNom(data.getNom());
        client.setPrenom(data.getPrenom());
        client.setTelephone(data.getTelephone());
        client.setEmail(data.getEmail());
        client.setImage(data.getImage());
        return repo.save(client);
    }

    // DELETE
    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        repo.deleteById(id);
    }
}
