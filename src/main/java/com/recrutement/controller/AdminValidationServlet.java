package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.InterviewDAO;
import com.recrutement.model.Application;
import com.recrutement.model.InterviewSlot;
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
import java.time.LocalDateTime;
import java.util.List;

@WebServlet(urlPatterns = {
        "/admin/application/validate",
        "/admin/application/pending",
        "/admin/interview/schedule"
})
public class AdminValidationServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private InterviewDAO interviewDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        applicationDAO = new ApplicationDAO();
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

        if ("/admin/application/pending".equals(path)) {
            handlePendingApplications(req, resp);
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

        try {
            if ("/admin/application/validate".equals(path)) {
                handleValidateApplication(req, resp, admin);
            } else if ("/admin/interview/schedule".equals(path)) {
                handleScheduleInterview(req, resp, admin);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=failed");
        }
    }

    /**
     * Afficher les candidatures en attente de validation
     */
    private void handlePendingApplications(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            List<Application> applications = applicationDAO.findAll();

            // Filtrer les candidatures non validées
            applications.removeIf(Application::isAdminValidated);

            req.setAttribute("pendingApplications", applications);
            req.getRequestDispatcher("/views/admin/pending-applications.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=loadFailed");
        }
    }

    /**
     * Valider une candidature (révéler l'identité à l'entreprise)
     */
    private void handleValidateApplication(HttpServletRequest req, HttpServletResponse resp, User admin)
            throws IOException {

        Long applicationId = Long.parseLong(req.getParameter("id"));
        String notes = req.getParameter("notes");

        Application application = applicationDAO.findById(applicationId);

        if (application == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/application/pending?error=notfound");
            return;
        }

        // Marquer comme validé
        application.setAdminValidated(true);
        application.setValidatedAt(LocalDateTime.now());
        application.setValidatedBy(admin.getId());
        application.setAdminNotes(notes);

        applicationDAO.update(application);

        // Notifier l'entreprise que l'identité du candidat est révélée
        notificationService.notifyEnterpriseApplicationValidated(application);

        resp.sendRedirect(req.getContextPath() + "/admin/application/pending?success=validated");
    }

    /**
     * Planifier un entretien après acceptation de l'entreprise
     */
    private void handleScheduleInterview(HttpServletRequest req, HttpServletResponse resp, User admin)
            throws IOException {

        Long applicationId = Long.parseLong(req.getParameter("applicationId"));
        Long slotId = Long.parseLong(req.getParameter("slotId"));
        String notes = req.getParameter("notes");

        Application application = applicationDAO.findById(applicationId);
        InterviewSlot slot = interviewDAO.findSlotById(slotId);

        if (application == null || slot == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
            return;
        }

        // Vérifier que l'entreprise a accepté la candidature
        if (!"ACCEPTEE".equals(application.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notaccepted");
            return;
        }

        // Créer l'entretien avec un nom de canal Agora généré
        // Le nom du canal sera généré après l'insertion pour utiliser l'ID de
        // l'interview
        Interview interview = new Interview(application, slot, "temp_channel");
        interview.setScheduledBy(admin.getId());
        interview.setNotes(notes);

        interviewDAO.saveInterview(interview);

        // Générer le nom du canal Agora en utilisant l'ID de l'interview
        com.recrutement.service.AgoraService agoraService = new com.recrutement.service.AgoraService();
        String channelName = agoraService.generateChannelName(interview.getId());
        interview.setChannelName(channelName);
        interviewDAO.updateInterview(interview);

        // Marquer le créneau comme non disponible
        slot.setAvailable(false);
        interviewDAO.updateSlot(slot);

        // Notifier le candidat de l'entretien planifié
        notificationService.notifyInterviewScheduled(interview);

        // Notifier l'entreprise de l'entretien planifié
        notificationService.notifyEnterpriseInterviewScheduled(interview);

        resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=interviewScheduled");
    }
}