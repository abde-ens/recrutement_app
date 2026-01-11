package com.recrutement.dao;

import com.recrutement.model.Notification;
import jakarta.persistence.EntityManager;
import java.util.List;

public class NotificationDAO {

    /**
     * Sauvegarder une notification
     */
    public void save(Notification notification) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(notification);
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
     * Récupérer toutes les notifications d'un utilisateur
     */
    public List<Notification> findByUserId(Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT n FROM Notification n " +
                "WHERE n.user.id = :userId " +
                "ORDER BY n.createdAt DESC",
                Notification.class)
                .setParameter("userId", userId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * Récupérer les notifications non lues d'un utilisateur
     */
    public List<Notification> findUnreadByUserId(Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT n FROM Notification n " +
                "WHERE n.user.id = :userId AND n.isRead = false " +
                "ORDER BY n.createdAt DESC",
                Notification.class)
                .setParameter("userId", userId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * Compter les notifications non lues
     */
    public long countUnreadByUserId(Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT COUNT(n) FROM Notification n " +
                "WHERE n.user.id = :userId AND n.isRead = false",
                Long.class)
                .setParameter("userId", userId)
                .getSingleResult();
        } finally {
            em.close();
        }
    }

    /**
     * Marquer une notification comme lue
     */
    public void markAsRead(Long notificationId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            Notification notification = em.find(Notification.class, notificationId);
            if (notification != null) {
                notification.setRead(true);
                em.merge(notification);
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

    /**
     * Marquer toutes les notifications d'un utilisateur comme lues
     */
    public void markAllAsRead(Long userId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.createQuery(
                "UPDATE Notification n SET n.isRead = true " +
                "WHERE n.user.id = :userId AND n.isRead = false")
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
     * Supprimer une notification
     */
    public void delete(Long notificationId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            Notification notification = em.find(Notification.class, notificationId);
            if (notification != null) {
                em.remove(notification);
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

    /**
     * Récupérer une notification par ID
     */
    public Notification findById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(Notification.class, id);
        } finally {
            em.close();
        }
    }
}