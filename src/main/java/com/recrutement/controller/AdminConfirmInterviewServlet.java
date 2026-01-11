package com.recrutement.controller;

import com.recrutement.dao.InterviewDAO;
import com.recrutement.model.Interview;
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
    "/admin/interviews/pending",
    "/admin/interview/confirm"
})
public class AdminConfirmInterviewServlet extends HttpServlet {

    private InterviewDAO interviewDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        interviewDAO = new InterviewDAO();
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

        String path = req.getServletPath();

        if ("/admin/interviews/pending".equals(path)) {
            handleViewPendingInterviews(req, resp);
        }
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

        String path = req.getServletPath();

        if ("/admin/interview/confirm".equals(path)) {
            handleConfirmInterview(req, resp, admin);
        }
    }

    /**
     * Afficher les entretiens proposés par les entreprises (status = SCHEDULED mais pas encore confirmés)
     */
    private void handleViewPendingInterviews(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            List<Interview> interviews = interviewDAO.findAllInterviews();
            
            // Filtrer pour ne garder que ceux en statut SCHEDULED
            // (on peut ajouter un champ "confirmedByAdmin" pour plus de clarté)
            interviews.removeIf(interview -> !"SCHEDULED".equals(interview.getStatus()));
            
            req.setAttribute("pendingInterviews", interviews);
            req.getRequestDispatcher("/views/admin/pending-interviews.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=loadFailed");
        }
    }

    /**
     * Admin confirme l'entretien et informe le candidat
     */
    private void handleConfirmInterview(HttpServletRequest req, HttpServletResponse resp, User admin) 
            throws IOException {
        
        try {
            Long interviewId = Long.parseLong(req.getParameter("id"));
            String adminMessage = req.getParameter("message"); // Message personnalisé pour le candidat
            
            Interview interview = interviewDAO.findInterviewById(interviewId);
            
            if (interview == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/interviews/pending?error=notfound");
                return;
            }
            
            // Mettre à jour les notes si message admin fourni
            if (adminMessage != null && !adminMessage.isEmpty()) {
                String currentNotes = interview.getNotes() != null ? interview.getNotes() : "";
                interview.setNotes(currentNotes + "\n[Admin] " + adminMessage);
                interviewDAO.updateInterview(interview);
            }
            
            // ✅ NOUVEAU : Notifier le candidat de l'entretien planifié
            notificationService.notifyInterviewScheduled(interview);
            
            // Optionnel : Notifier aussi l'entreprise pour confirmation
            notificationService.notifyEnterpriseInterviewConfirmed(interview);
            
            resp.sendRedirect(req.getContextPath() + "/admin/interviews/pending?success=confirmed");
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/interviews/pending?error=confirmFailed");
        }
    }
}