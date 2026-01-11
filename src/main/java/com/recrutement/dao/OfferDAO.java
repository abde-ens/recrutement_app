package com.recrutement.dao;

import com.recrutement.model.JobOffer;
import jakarta.persistence.EntityManager;
import java.util.List;

public class OfferDAO {

    public void save(JobOffer offer) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(offer);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            e.printStackTrace();
            throw new RuntimeException("Erreur lors de la sauvegarde de l'offre: " + e.getMessage(), e);
        } finally {
            em.close();
        }
    }

    public void update(JobOffer offer) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(offer);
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
            JobOffer offer = em.find(JobOffer.class, id);
            if (offer != null) {
                em.remove(offer);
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

    public List<JobOffer> findAll() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT DISTINCT o FROM JobOffer o LEFT JOIN FETCH o.enterprise ORDER BY o.publishedDate DESC", 
                JobOffer.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<JobOffer> findByEnterpriseId(Long enterpriseId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT DISTINCT o FROM JobOffer o LEFT JOIN FETCH o.enterprise WHERE o.enterprise.id = :eid ORDER BY o.publishedDate DESC",
                JobOffer.class)
                .setParameter("eid", enterpriseId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public JobOffer findById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT o FROM JobOffer o LEFT JOIN FETCH o.enterprise WHERE o.id = :id", 
                JobOffer.class)
                .setParameter("id", id)
                .getSingleResult();
        } catch (Exception e) {
            return null;
        } finally {
            em.close();
        }
    }
}