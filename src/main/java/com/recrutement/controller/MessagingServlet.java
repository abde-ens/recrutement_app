package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.MessageDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Application;
import com.recrutement.model.Message;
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

@WebServlet(urlPatterns = {
    "/messages",
    "/messages/send",
    "/admin/messages/pending",
    "/admin/messages/validate"
})
public class MessagingServlet extends HttpServlet {

    private MessageDAO messageDAO;
    private ApplicationDAO applicationDAO;
    private UserDAO userDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        messageDAO = new MessageDAO();
        applicationDAO = new ApplicationDAO();
        userDAO = new UserDAO();
        notificationService = new NotificationService();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/messages".equals(path)) {
            handleViewMessages(req, resp, user);
        } else if ("/admin/messages/pending".equals(path)) {
            handleAdminPendingMessages(req, resp, user);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/messages/send".equals(path)) {
            handleSendMessage(req, resp, user);
        } else if ("/admin/messages/validate".equals(path)) {
            handleValidateMessage(req, resp, user);
        }
    }

    /**
     * Afficher les messages d'une candidature
     */
    private void handleViewMessages(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws ServletException, IOException {
        
        try {
            Long applicationId = Long.parseLong(req.getParameter("applicationId"));
            Application application = applicationDAO.findById(applicationId);
            
            if (application == null) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Vérifier que la candidature est acceptée
            if (!"ACCEPTEE".equals(application.getStatus())) {
                req.setAttribute("error", "La messagerie n'est disponible que pour les candidatures acceptées");
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Vérifier que l'utilisateur a le droit d'accéder à cette conversation
            boolean hasAccess = false;
            if ("CANDIDATE".equals(user.getRole()) && application.getCandidate().getId().equals(user.getId())) {
                hasAccess = true;
            } else if ("ENTERPRISE".equals(user.getRole()) && application.getJobOffer().getEnterprise().getId().equals(user.getId())) {
                hasAccess = true;
            }

            if (!hasAccess) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Récupérer les messages validés
            List<Message> messages = messageDAO.findByApplicationId(applicationId);
            
            // Marquer les messages comme lus
            messageDAO.markAsRead(applicationId, user.getId());
            
            req.setAttribute("application", application);
            req.setAttribute("messages", messages);
            
            String viewPath = "CANDIDATE".equals(user.getRole()) 
                ? "/views/candidate/messages.jsp" 
                : "/views/enterprise/messages.jsp";
            
            req.getRequestDispatcher(viewPath).forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        }
    }

    /**
     * Envoyer un message (en attente de validation)
     */
    private void handleSendMessage(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        try {
            Long applicationId = Long.parseLong(req.getParameter("applicationId"));
            String content = req.getParameter("content");
            
            if (content == null || content.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/messages?applicationId=" + applicationId + "&error=empty");
                return;
            }

            Application application = applicationDAO.findById(applicationId);
            
            if (application == null || !"ACCEPTEE".equals(application.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Déterminer le destinataire
            User receiver = null;
            if ("CANDIDATE".equals(user.getRole()) && application.getCandidate().getId().equals(user.getId())) {
                receiver = application.getJobOffer().getEnterprise();
            } else if ("ENTERPRISE".equals(user.getRole()) && application.getJobOffer().getEnterprise().getId().equals(user.getId())) {
                receiver = application.getCandidate();
            } else {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }

            // Créer le message (non validé)
            Message message = new Message(application, user, receiver, content);
            messageDAO.save(message);

            // Notifier les admins qu'un message est en attente de validation
            notificationService.notifyAdminNewMessage(message);

            resp.sendRedirect(req.getContextPath() + "/messages?applicationId=" + applicationId + "&success=sent");
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        }
    }

    /**
     * Admin: Afficher les messages en attente de validation
     */
    private void handleAdminPendingMessages(HttpServletRequest req, HttpServletResponse resp, User admin) 
            throws ServletException, IOException {
        
        if (!"ADMIN".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            List<Message> pendingMessages = messageDAO.findPendingValidation();
            req.setAttribute("pendingMessages", pendingMessages);
            req.getRequestDispatcher("/views/admin/pending-messages.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        }
    }

    /**
     * Admin: Valider un message
     */
    private void handleValidateMessage(HttpServletRequest req, HttpServletResponse resp, User admin) 
            throws IOException {
        
        if (!"ADMIN".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            Long messageId = Long.parseLong(req.getParameter("id"));
            String action = req.getParameter("action"); // "approve" ou "reject"
            
            Message message = messageDAO.findById(messageId);
            
            if (message == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/messages/pending?error=notfound");
                return;
            }

            if ("approve".equals(action)) {
                message.setValidated(true);
                message.setValidatedAt(java.time.LocalDateTime.now());
                message.setValidatedBy(admin.getId());
                messageDAO.update(message);

                // Notifier le destinataire
                notificationService.notifyNewMessage(message);
                
                resp.sendRedirect(req.getContextPath() + "/admin/messages/pending?success=approved");
            } else {
                // Rejeter = supprimer le message
                // On pourrait aussi garder le message avec un flag "rejected"
                resp.sendRedirect(req.getContextPath() + "/admin/messages/pending?success=rejected");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/messages/pending?error=failed");
        }
    }
}