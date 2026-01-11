package com.recrutement.dao;

import com.recrutement.model.RegistrationRequest;
import jakarta.persistence.EntityManager;
import java.util.List;

/**
 * Data Access Object for managing RegistrationRequest entities.
 * Handles CRUD operations for user registration requests pending admin
 * approval.
 */
public class RegistrationRequestDAO {

    public void save(RegistrationRequest request) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(request);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    public void update(RegistrationRequest request) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(request);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    public void delete(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            RegistrationRequest request = em.find(RegistrationRequest.class, id);
            if (request != null) {
                em.remove(request);
            }
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    public RegistrationRequest findById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(RegistrationRequest.class, id);
        } finally {
            em.close();
        }
    }

    public List<RegistrationRequest> findPending() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT r FROM RegistrationRequest r WHERE r.status = 'PENDING' ORDER BY r.requestedAt DESC",
                    RegistrationRequest.class)
                    .getResultList();
        } finally {
            em.close();
        }
    }

    public List<RegistrationRequest> findAll() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT r FROM RegistrationRequest r ORDER BY r.requestedAt DESC",
                    RegistrationRequest.class)
                    .getResultList();
        } finally {
            em.close();
        }
    }

    public long countPending() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT COUNT(r) FROM RegistrationRequest r WHERE r.status = 'PENDING'",
                    Long.class)
                    .getSingleResult();
        } finally {
            em.close();
        }
    }
}