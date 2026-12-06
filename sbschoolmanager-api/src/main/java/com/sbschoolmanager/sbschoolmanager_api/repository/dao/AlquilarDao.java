package com.sbschoolmanager.sbschoolmanager_api.repository.dao;

import com.sbschoolmanager.sbschoolmanager_api.model.Alquilar;
import com.sbschoolmanager.sbschoolmanager_api.model.AlquilarId;
import java.util.List;
import java.util.Optional;
import java.time.LocalDateTime;

public interface AlquilarDao {
    List<Alquilar> findAll();
    Optional<Alquilar> findById(AlquilarId id);
    List<Alquilar>  findByAlumnoCodAlumno(Integer codAlumno);
    Alquilar save(Alquilar alquilar);
    boolean existeAlquilerCreadoAntesDe(Integer codMaterial, LocalDateTime limite);
    void deleteByCodMaterial(Integer codMaterial);
}
