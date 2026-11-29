package com.smartpresence.backend.controller;

import com.smartpresence.backend.model.Profesor;
import com.smartpresence.backend.repository.ProfesorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/profesores")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class ProfesorController {

    private final ProfesorRepository profesorRepository;

    @GetMapping
    public List<Profesor> obtenerTodos() {
        return profesorRepository.findAll();
    }

    @PostMapping
    public ResponseEntity<?> crearProfesor(@RequestBody Profesor nuevoProfesor) {
        if (profesorRepository.findByUidTarjeta(nuevoProfesor.getUidTarjeta()).isPresent()) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                                 .body(Map.of("error", "Ya existe un profesor con esa tarjeta RFID"));
        }

        nuevoProfesor.setEnElCentro(false); // Siempre empieza fuera del centro
        Profesor guardado = profesorRepository.save(nuevoProfesor);

        return ResponseEntity.status(HttpStatus.CREATED).body(guardado);
    }
}