package com.recrutement.controller;

import com.recrutement.dao.RegistrationRequestDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Candidate;
import com.recrutement.model.Enterprise;
import com.recrutement.model.RegistrationRequest;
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

/**
 * Servlet handling registration request approvals and rejections by admin users.
 * Manages the workflow for converting pending registration requests into active user accounts.
 */
@WebServlet(urlPatterns = {"/admin/registration/approve", "/admin/registration/reject"})
public class RegistrationServlet extends HttpServlet {

    private RegistrationRequestDAO registrationRequestDAO;
    private UserDAO userDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        registrationRequestDAO = new RegistrationRequestDAO();
        userDAO = new UserDAO();
        notificationService = new NotificationService();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        User admin = (User) session.getAttribute("user");

        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        
        try {
            Long requestId = Long.parseLong(req.getParameter("id"));
            RegistrationRequest registrationRequest = registrationRequestDAO.findById(requestId);

            if (registrationRequest == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
                return;
            }

            if ("/admin/registration/approve".equals(path)) {
                handleApprove(registrationRequest);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=approved");
            } else if ("/admin/registration/reject".equals(path)) {
                handleReject(registrationRequest);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=rejected");
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=invalidid");
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=failed");
        }
    }

    private void handleApprove(RegistrationRequest request) {
        // Create the user based on account type
        User user;
        
        if ("CANDIDATE".equals(request.getAccountType())) {
            Candidate candidate = new Candidate();
            candidate.setEmail(request.getEmail());
            candidate.setPassword(request.getPassword());
            candidate.setName(request.getName());
            candidate.setPhoneNumber(request.getPhoneNumber());
            candidate.setRole("CANDIDATE");
            user = candidate;
            
        } else if ("ENTERPRISE".equals(request.getAccountType())) {
            Enterprise enterprise = new Enterprise();
            enterprise.setEmail(request.getEmail());
            enterprise.setPassword(request.getPassword());
            enterprise.setName(request.getName());
            enterprise.setPhoneNumber(request.getPhoneNumber());
            enterprise.setAddress(request.getAddress());
            enterprise.setRole("ENTERPRISE");
            user = enterprise;
            
        } else {
            throw new IllegalArgumentException("Invalid account type: " + request.getAccountType());
        }

        // Save the user
        userDAO.save(user);

        // Update the registration request
        request.setStatus("APPROVED");
        request.setProcessedAt(LocalDateTime.now());
        registrationRequestDAO.update(request);

        // Notify user of approval (optional)
        notificationService.createSystemNotification(
            user, 
            "Votre demande d'inscription a été approuvée ! Vous pouvez maintenant vous connecter."
        );
    }

    private void handleReject(RegistrationRequest request) {
        // Update the registration request
        request.setStatus("REJECTED");
        request.setProcessedAt(LocalDateTime.now());
        registrationRequestDAO.update(request);

        // Note: Cannot notify user as they don't have an account yet
        // You could send an email here if email service is implemented
    }
}