package com.recrutement.dao;

import com.recrutement.model.Message;
import jakarta.persistence.EntityManager;
import java.util.List;

public class MessageDAO {

    public void save(Message message) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(message);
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

    public void update(Message message) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(message);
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

    public Message findById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(Message.class, id);
        } finally {
            em.close();
        }
    }

    /**
     * Récupérer tous les messages d'une candidature (validés seulement)
     */
    public List<Message> findByApplicationId(Long applicationId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT m FROM Message m " +
                "WHERE m.application.id = :appId AND m.isValidated = true " +
                "ORDER BY m.sentAt ASC",
                Message.class)
                .setParameter("appId", applicationId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * Récupérer les messages en attente de validation par l'admin
     */
    public List<Message> findPendingValidation() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT m FROM Message m " +
                "WHERE m.isValidated = false " +
                "ORDER BY m.sentAt DESC",
                Message.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * Compter les messages non lus pour un utilisateur
     */
    public long countUnreadByUser(Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT COUNT(m) FROM Message m " +
                "WHERE m.receiver.id = :userId AND m.isRead = false AND m.isValidated = true",
                Long.class)
                .setParameter("userId", userId)
                .getSingleResult();
        } finally {
            em.close();
        }
    }

    /**
     * Marquer tous les messages d'une conversation comme lus
     */
    public void markAsRead(Long applicationId, Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.createQuery(
                "UPDATE Message m SET m.isRead = true " +
                "WHERE m.application.id = :appId AND m.receiver.id = :userId AND m.isRead = false")
                .setParameter("appId", applicationId)
                .setParameter("userId", userId)
                .executeUpdate();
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

    /**
     * Compter les messages en attente de validation
     */
    public long countPendingValidation() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT COUNT(m) FROM Message m WHERE m.isValidated = false",
                Long.class)
                .getSingleResult();
        } finally {
            em.close();
        }
    }
}