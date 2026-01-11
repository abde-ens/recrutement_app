package com.recrutement.controller;

import com.recrutement.dao.InterviewDAO;
import com.recrutement.model.Interview;
import com.recrutement.model.User;
import com.recrutement.service.AgoraService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

@WebServlet(urlPatterns = {
        "/enterprise/interviews",
        "/enterprise/interview/join"
})
public class EnterpriseInterviewsServlet extends HttpServlet {

    private InterviewDAO interviewDAO;
    private AgoraService agoraService;

    @Override
    public void init() throws ServletException {
        interviewDAO = new InterviewDAO();
        agoraService = new AgoraService();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User enterprise = (User) session.getAttribute("user");

        if (enterprise == null || !"ENTERPRISE".equals(enterprise.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/enterprise/interviews".equals(path)) {
            handleInterviewsList(req, resp, enterprise);
        } else if ("/enterprise/interview/join".equals(path)) {
            handleJoinInterview(req, resp, enterprise);
        }
    }

    /**
     * Display list of interviews for the enterprise
     */
    private void handleInterviewsList(HttpServletRequest req, HttpServletResponse resp, User enterprise)
            throws ServletException, IOException {

        try {
            List<Interview> interviews = interviewDAO.findInterviewsByEnterprise(enterprise.getId());

            req.setAttribute("interviews", interviews);
            req.setAttribute("currentTime", LocalDateTime.now());
            req.getRequestDispatcher("/views/enterprise/interviews.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/dashboard?error=loadFailed");
        }
    }

    /**
     * Join an interview - generate Agora token and redirect to video call page
     * Access is only allowed 15 minutes before the interview start time
     */
    private void handleJoinInterview(HttpServletRequest req, HttpServletResponse resp, User enterprise)
            throws ServletException, IOException {

        try {
            Long interviewId = Long.parseLong(req.getParameter("id"));
            Interview interview = interviewDAO.findInterviewById(interviewId);

            if (interview == null) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/interviews?error=notfound");
                return;
            }

            // Verify this interview belongs to this enterprise
            if (!interview.getApplication().getJobOffer().getEnterprise().getId().equals(enterprise.getId())) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/interviews?error=unauthorized");
                return;
            }

            // Check if interview is in SCHEDULED status
            if (!"SCHEDULED".equals(interview.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/interviews?error=notscheduled");
                return;
            }

            // Check if enterprise is trying to join within 15 minutes before start time
            LocalDateTime now = LocalDateTime.now();
            LocalDateTime startTime = interview.getInterviewSlot().getStartTime();
            long minutesUntilStart = ChronoUnit.MINUTES.between(now, startTime);

            // Allow access 15 minutes before and up to 2 hours after start (in case
            // interview runs long)
            if (minutesUntilStart > 15) {
                req.setAttribute("error", "tooEarly");
                req.setAttribute("minutesRemaining", minutesUntilStart);
                req.getRequestDispatcher("/views/enterprise/interviews.jsp").forward(req, resp);
                return;
            }

            if (minutesUntilStart < -120) { // More than 2 hours past start time
                resp.sendRedirect(req.getContextPath() + "/enterprise/interviews?error=expired");
                return;
            }

            // Generate Agora token for enterprise (host role)
            String channelName = interview.getChannelName();
            int uid = agoraService.generateUid(enterprise.getId());
            String token = agoraService.generateHostToken(channelName, uid);

            // Pass data to video call page
            req.setAttribute("interview", interview);
            req.setAttribute("channelName", channelName);
            req.setAttribute("agoraAppId", agoraService.getAppId());
            req.setAttribute("agoraToken", token);
            req.setAttribute("agoraUid", uid);
            req.setAttribute("userRole", "host");

            req.getRequestDispatcher("/views/enterprise/video-call.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/interviews?error=failed");
        }
    }
}
