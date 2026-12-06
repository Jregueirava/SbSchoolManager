package com.sbschoolmanager.sbschoolmanager_api.service;

import com.sbschoolmanager.sbschoolmanager_api.model.Material;
import com.sbschoolmanager.sbschoolmanager_api.repository.MaterialRepository;
import com.sbschoolmanager.sbschoolmanager_api.repository.AlquilarRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Optional;
import java.time.Duration;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class MaterialService {

    private static final Duration VENTANA_BORRADO = Duration.ofMinutes(5);
    private final AlquilarRepository alquilarRepository;
    private final MaterialRepository materialRepository;

    public List<Material> obtenerTodos() {
        return materialRepository.findAll();
    }

    public Optional<Material> obtenerPorId(Integer id) {
        return materialRepository.findById(id);
    }

    public List<Material> obtenerPorAlumno(Integer codAlumno) {
        return materialRepository.findByAlumnoCodAlumno(codAlumno);
    }

    public Material guardar(Material material) {
        return materialRepository.save(material);
    }

    /*
    * 1. Calcula el límite: la hora actual menos 5 minutos.
    * 2. Si existe algún alquiler de ese material creado antes del límite, lanza el 409 y no se borra nada.
    * 3. Si no, borra primero los alquileres (los recién creados) y después el material.
    * 4. @Transactional hace que los dos borrados sean una sola operación: si falla el segundo, el primero se deshace.
    * */
    @Transactional
    public void eliminar(Integer codMaterial) {
        LocalDateTime limite = LocalDateTime.now().minus(VENTANA_BORRADO);

        if (alquilarRepository.existeAlquilerCreadoAntesDe(codMaterial, limite)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "El material está alquilado y solo se puede eliminar durante "
                            + "los 5 primeros minutos tras crear el alquiler");
        }

        alquilarRepository.eliminarPorMaterial(codMaterial);
        materialRepository.deleteById(codMaterial);
    }

}
