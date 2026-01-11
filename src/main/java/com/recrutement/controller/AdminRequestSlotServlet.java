package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.model.Application;
import com.recrutement.model.User;
import com.recrutement.service.NotificationService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

@WebServlet(urlPatterns = {
    "/admin/interviews/request-slot",
    "/admin/interview/request-slot"
})
public class AdminRequestSlotServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        applicationDAO = new ApplicationDAO();
        notificationService = new NotificationService();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User admin = (User) session.getAttribute("user");

        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        handleViewAcceptedApplications(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User admin = (User) session.getAttribute("user");

        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        handleRequestSlot(req, resp);
    }

    /**
     * Afficher les candidatures acceptées sans entretien planifié
     */
    private void handleViewAcceptedApplications(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // Récupérer toutes les candidatures acceptées
            List<Application> applications = applicationDAO.findAll();
            
            applications = applications.stream()
                .filter(app -> "ACCEPTEE".equals(app.getStatus()))
                .collect(Collectors.toList());
            
            req.setAttribute("acceptedApplications", applications);
            req.getRequestDispatcher("/views/admin/request-interview-slot.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=loadFailed");
        }
    }

    /**
     * Envoyer une demande à l'entreprise pour définir un créneau
     */
    private void handleRequestSlot(HttpServletRequest req, HttpServletResponse resp) 
            throws IOException {
        
        try {
            Long applicationId = Long.parseLong(req.getParameter("applicationId"));
            String adminMessage = req.getParameter("message"); // Message optionnel pour l'entreprise
            
            Application application = applicationDAO.findById(applicationId);
            
            if (application == null || !"ACCEPTEE".equals(application.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/admin/interviews/request-slot?error=invalid");
                return;
            }
            
            // Notifier l'entreprise qu'elle doit définir un créneau
            notificationService.notifyEnterpriseToDefineSlot(application);
            
            // Si message admin fourni, l'ajouter aux notes de la candidature
            if (adminMessage != null && !adminMessage.isEmpty()) {
                String currentNotes = application.getAdminNotes() != null ? application.getAdminNotes() : "";
                application.setAdminNotes(currentNotes + "\n[Demande entretien] " + adminMessage);
                applicationDAO.update(application);
            }
            
            resp.sendRedirect(req.getContextPath() + "/admin/interviews/request-slot?success=requested");
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/interviews/request-slot?error=failed");
        }
    }
}