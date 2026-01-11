package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.OfferDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Application;
import com.recrutement.model.Candidate;
import com.recrutement.model.JobOffer;
import com.recrutement.model.User;
import com.recrutement.service.NotificationService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(urlPatterns = {"/application/apply", "/application/status", "/application/delete"})
public class ApplicationServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private OfferDAO offerDAO;
    private UserDAO userDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        applicationDAO = new ApplicationDAO();
        offerDAO = new OfferDAO();
        userDAO = new UserDAO();
        notificationService = new NotificationService();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/application/apply".equals(path)) {
            handleApply(req, resp, user);
        } else if ("/application/status".equals(path)) {
            handleStatusChange(req, resp, user);
        } else if ("/application/delete".equals(path)) {
            handleDelete(req, resp, user);
        }
    }

    /**
     * Gérer une nouvelle candidature
     */
    private void handleApply(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        if (!"CANDIDATE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
            return;
        }

        try {
            Long offerId = Long.parseLong(req.getParameter("offerId"));
            String coverLetter = req.getParameter("coverLetter");

            // Vérifier si déjà candidaté
            if (applicationDAO.hasApplied(user.getId(), offerId)) {
                resp.sendRedirect(req.getContextPath() + "/candidate/offers?error=alreadyApplied");
                return;
            }

            Candidate candidate = (Candidate) userDAO.findById(user.getId());
            JobOffer offer = offerDAO.findById(offerId);

            if (offer == null) {
                resp.sendRedirect(req.getContextPath() + "/candidate/offers?error=offerNotFound");
                return;
            }

            Application application = new Application(candidate, offer, coverLetter);
            applicationDAO.save(application);

            // Notifier l'entreprise (anonymement)
            notificationService.notifyNewApplication(application);

            // Notifier l'admin pour validation
            notificationService.notifyAdminNewApplication(application);

            resp.sendRedirect(req.getContextPath() + "/candidate/applications?success=applied");
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/candidate/offers?error=applicationFailed");
        }
    }

    /**
     * Gérer changement de statut (accepté/refusé) par l'entreprise
     */
    private void handleStatusChange(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        if (!"ENTERPRISE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
            return;
        }

        try {
            Long applicationId = Long.parseLong(req.getParameter("id"));
            String newStatus = req.getParameter("status");

            if (!newStatus.equals("ACCEPTEE") && !newStatus.equals("REFUSEE")) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/applications?error=invalidStatus");
                return;
            }

            Application application = applicationDAO.findById(applicationId);
            
            if (application == null || 
                !application.getJobOffer().getEnterprise().getId().equals(user.getId())) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/applications?error=unauthorized");
                return;
            }

            // Vérifier que l'admin a validé la candidature
            if (!application.isAdminValidated()) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/applications?error=notvalidated");
                return;
            }

            String oldStatus = application.getStatus();
            application.setStatus(newStatus);
            applicationDAO.update(application);

            // Notifier le candidat du changement de statut
            notificationService.notifyApplicationStatusChange(application, oldStatus);

            // ✅ Si acceptée : Notifier l'admin pour demander à l'entreprise de définir un créneau
            if ("ACCEPTEE".equals(newStatus)) {
                notificationService.notifyAdminToRequestInterviewSlot(application);
            }

            resp.sendRedirect(req.getContextPath() + "/enterprise/applications?success=statusUpdated");
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/applications?error=updateFailed");
        }
    }

    /**
     * Supprimer une candidature
     */
    private void handleDelete(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        try {
            Long applicationId = Long.parseLong(req.getParameter("id"));
            Application application = applicationDAO.findById(applicationId);

            if (application == null) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Vérifier les permissions
            boolean isCandidate = "CANDIDATE".equals(user.getRole()) && 
                                 application.getCandidate().getId().equals(user.getId());
            boolean isAdmin = "ADMIN".equals(user.getRole());

            if (!isCandidate && !isAdmin) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            applicationDAO.delete(applicationId);

            if (isAdmin) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=deleted");
            } else {
                resp.sendRedirect(req.getContextPath() + "/candidate/applications?success=deleted");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/index.jsp?error=deleteFailed");
        }
    }
}