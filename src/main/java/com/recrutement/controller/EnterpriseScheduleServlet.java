package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.InterviewDAO;
import com.recrutement.model.Application;
import com.recrutement.model.Interview;
import com.recrutement.model.InterviewSlot;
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
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet(urlPatterns = {
        "/enterprise/interview/schedule",
        "/enterprise/accepted-applications"
})
public class EnterpriseScheduleServlet extends HttpServlet {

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
        User user = (User) session.getAttribute("user");

        if (user == null || !"ENTERPRISE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/enterprise/accepted-applications".equals(path)) {
            handleViewAcceptedApplications(req, resp, user);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (User) session.getAttribute("user");

        if (user == null || !"ENTERPRISE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/enterprise/interview/schedule".equals(path)) {
            handleScheduleInterview(req, resp, user);
        }
    }

    /**
     * Afficher les candidatures acceptées sans entretien planifié
     */
    private void handleViewAcceptedApplications(HttpServletRequest req, HttpServletResponse resp, User user)
            throws ServletException, IOException {

        try {
            // Récupérer toutes les candidatures de l'entreprise
            List<Application> applications = applicationDAO.findByEnterpriseId(user.getId());

            // Filtrer pour ne garder que les acceptées sans entretien
            applications.removeIf(app -> !("ACCEPTEE".equals(app.getStatus())) ||
                    interviewDAO.findInterviewByApplication(app.getId()) != null);

            req.setAttribute("acceptedApplications", applications);
            req.getRequestDispatcher("/views/enterprise/schedule-interview.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/dashboard?error=loadFailed");
        }
    }

    /**
     * Planifier un entretien (créneau + lien Meet définis par l'entreprise)
     */
    private void handleScheduleInterview(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {

        try {
            Long applicationId = Long.parseLong(req.getParameter("applicationId"));
            String startTimeStr = req.getParameter("startTime");
            String endTimeStr = req.getParameter("endTime");
            String notes = req.getParameter("notes");

            Application application = applicationDAO.findById(applicationId);

            if (application == null ||
                    !application.getJobOffer().getEnterprise().getId().equals(user.getId()) ||
                    !"ACCEPTEE".equals(application.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/accepted-applications?error=unauthorized");
                return;
            }

            // Vérifier qu'il n'y a pas déjà un entretien
            if (interviewDAO.findInterviewByApplication(applicationId) != null) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/accepted-applications?error=alreadyScheduled");
                return;
            }

            // Parser les dates
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
            LocalDateTime startTime = LocalDateTime.parse(startTimeStr, formatter);
            LocalDateTime endTime = LocalDateTime.parse(endTimeStr, formatter);

            // Vérifier que le créneau est dans le futur
            if (startTime.isBefore(LocalDateTime.now())) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/accepted-applications?error=pasttime");
                return;
            }

            // Créer le créneau
            InterviewSlot slot = new InterviewSlot(application.getJobOffer().getEnterprise(), startTime, endTime);
            slot.setAvailable(false); // Directement marqué comme utilisé
            interviewDAO.saveSlot(slot);

            // Générer un nom de canal Agora unique
            String channelName = "interview_" + applicationId + "_" + System.currentTimeMillis();

            // Créer l'entretien
            Interview interview = new Interview(application, slot, channelName);
            interview.setNotes(notes);
            interview.setScheduledBy(user.getId()); // L'entreprise qui planifie
            interviewDAO.saveInterview(interview);

            // ✅ Notifier l'admin que l'entreprise a défini le créneau
            notificationService.notifyAdminInterviewSlotDefined(interview);

            resp.sendRedirect(req.getContextPath() + "/enterprise/accepted-applications?success=scheduled");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/accepted-applications?error=scheduleFailed");
        }
    }
}