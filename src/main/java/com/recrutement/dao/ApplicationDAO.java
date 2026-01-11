package com.recrutement.dao;

import com.recrutement.model.Application;
import jakarta.persistence.EntityManager;
import java.util.List;

public class ApplicationDAO {

    public void save(Application application) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(application);
            em.getTransaction().commit();
        } catch (Exception e) {
            em.getTransaction().rollback();
            throw e;
        } finally {
            em.close();
        }
    }

    public void update(Application application) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(application);
            em.getTransaction().commit();
        } catch (Exception e) {
            em.getTransaction().rollback();
            throw e;
        } finally {
            em.close();
        }
    }

    public Application findById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(Application.class, id);
        } finally {
            em.close();
        }
    }

    public List<Application> findByCandidateId(Long candidateId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM Application a " +
                    "WHERE a.candidate.id = :cid " +
                    "ORDER BY a.applicationDate DESC",
                    Application.class)
                .setParameter("cid", candidateId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * ORIGINAL METHOD (kept)
     */
    public List<Application> findByJobOfferId(Long jobOfferId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM Application a " +
                    "WHERE a.jobOffer.id = :oid " +
                    "ORDER BY a.applicationDate DESC",
                    Application.class)
                .setParameter("oid", jobOfferId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * ✅ ADDED METHOD (for EnterpriseServlet compatibility)
     */
    public List<Application> findByOfferId(Long offerId) {
        return findByJobOfferId(offerId);
    }

    public List<Application> findByEnterpriseId(Long enterpriseId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM Application a " +
                    "WHERE a.jobOffer.enterprise.id = :eid " +
                    "ORDER BY a.applicationDate DESC",
                    Application.class)
                .setParameter("eid", enterpriseId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<Application> findAll() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM Application a ORDER BY a.applicationDate DESC",
                    Application.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public boolean hasApplied(Long candidateId, Long jobOfferId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            Long count = em.createQuery(
                    "SELECT COUNT(a) FROM Application a " +
                    "WHERE a.candidate.id = :cid AND a.jobOffer.id = :oid",
                    Long.class)
                .setParameter("cid", candidateId)
                .setParameter("oid", jobOfferId)
                .getSingleResult();
            return count > 0;
        } finally {
            em.close();
        }
    }

    public void delete(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            Application app = em.find(Application.class, id);
            if (app != null) {
                em.remove(app);
            }
            em.getTransaction().commit();
        } catch (Exception e) {
            em.getTransaction().rollback();
            throw e;
        } finally {
            em.close();
        }
    }
}
