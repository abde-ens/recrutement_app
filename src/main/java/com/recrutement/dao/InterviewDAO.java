package com.recrutement.dao;

import com.recrutement.model.Interview;
import com.recrutement.model.InterviewSlot;
import jakarta.persistence.EntityManager;
import java.time.LocalDateTime;
import java.util.List;

public class InterviewDAO {

    // ==================== INTERVIEW SLOT METHODS ====================
    
    public void saveSlot(InterviewSlot slot) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(slot);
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

    public List<InterviewSlot> findAvailableSlotsByEnterprise(Long enterpriseId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT s FROM InterviewSlot s " +
                "WHERE s.enterprise.id = :eid " +
                "AND s.isAvailable = true " +
                "AND s.startTime > :now " +
                "ORDER BY s.startTime ASC",
                InterviewSlot.class)
                .setParameter("eid", enterpriseId)
                .setParameter("now", LocalDateTime.now())
                .getResultList();
        } finally {
            em.close();
        }
    }

    public InterviewSlot findSlotById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(InterviewSlot.class, id);
        } finally {
            em.close();
        }
    }

    public void updateSlot(InterviewSlot slot) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(slot);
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

    public void deleteSlot(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            InterviewSlot slot = em.find(InterviewSlot.class, id);
            if (slot != null) {
                em.remove(slot);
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

    // ==================== INTERVIEW METHODS ====================
    
    public void saveInterview(Interview interview) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(interview);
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

    public Interview findInterviewById(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.find(Interview.class, id);
        } finally {
            em.close();
        }
    }

    public Interview findInterviewByApplication(Long applicationId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT i FROM Interview i WHERE i.application.id = :appId",
                Interview.class)
                .setParameter("appId", applicationId)
                .getSingleResult();
        } catch (Exception e) {
            return null;
        } finally {
            em.close();
        }
    }

    public List<Interview> findInterviewsByCandidate(Long candidateId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT i FROM Interview i " +
                "WHERE i.application.candidate.id = :cid " +
                "ORDER BY i.interviewSlot.startTime DESC",
                Interview.class)
                .setParameter("cid", candidateId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<Interview> findInterviewsByEnterprise(Long enterpriseId) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT i FROM Interview i " +
                "WHERE i.application.jobOffer.enterprise.id = :eid " +
                "ORDER BY i.interviewSlot.startTime DESC",
                Interview.class)
                .setParameter("eid", enterpriseId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<Interview> findAllInterviews() {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            return em.createQuery(
                "SELECT i FROM Interview i ORDER BY i.createdAt DESC",
                Interview.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public void updateInterview(Interview interview) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(interview);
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

    public void deleteInterview(Long id) {
        EntityManager em = JPAUtil.getEntityManager();
        try {
            em.getTransaction().begin();
            Interview interview = em.find(Interview.class, id);
            if (interview != null) {
                em.remove(interview);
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
}