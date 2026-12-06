package com.sbschoolmanager.sbschoolmanager_api.repository.dao;

import com.sbschoolmanager.sbschoolmanager_api.model.Alquilar;
import com.sbschoolmanager.sbschoolmanager_api.model.AlquilarId;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.time.LocalDateTime;

@Repository
public class AlquilarDaoImpl implements AlquilarDao{

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public List<Alquilar> findAll() {
        return entityManager
                .createQuery("SELECT a FROM Alquilar a", Alquilar.class)
                .getResultList();
    }

    @Override
    public Optional<Alquilar> findById(AlquilarId id) {
        return Optional.ofNullable(
                entityManager.find(Alquilar.class, id)
        );
    }

    @Override
    public List<Alquilar> findByAlumnoCodAlumno(Integer codAlumno) {
        return entityManager
                .createQuery(
                        "SELECT a FROM Alquilar a WHERE a.alumno.codAlumno = :codAlumno", Alquilar.class)
                .setParameter("codAlumno", codAlumno)
                .getResultList();
    }

    // Cuenta los alquileres de material creados antes del límite(hace más de 5 mins)
    @Override
    public boolean existeAlquilerCreadoAntesDe(Integer codMaterial, LocalDateTime limite) {
        Long total = entityManager
                .createQuery("""
                    SELECT COUNT(a)
                    FROM Alquilar a
                    WHERE a.id.codMaterial = :codMaterial
                      AND a.fechaCreacion < :limite
                    """, Long.class)
                .setParameter("codMaterial", codMaterial)
                .setParameter("limite", limite)
                .getSingleResult();

        return total > 0;
    }
    // Borra todos los alquileres de ese material
    @Override
    @Transactional
    public void deleteByCodMaterial(Integer codMaterial) {
        entityManager
                .createQuery("DELETE FROM Alquilar a WHERE a.id.codMaterial = :codMaterial")
                .setParameter("codMaterial", codMaterial)
                .executeUpdate();
    }

    @Override
    @Transactional
    public Alquilar save(Alquilar alquilar) {
        return entityManager.merge(alquilar); // Al ser clave compuesta se usa merge, jpa gestiona si es insert o update por la clave(existente o no)
    }
}
