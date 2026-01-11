package com.recrutement.controller;

import com.recrutement.dao.RegistrationRequestDAO;
import com.recrutement.dao.UserDAO;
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

@WebServlet(urlPatterns = {"/login", "/register", "/logout"})
public class AuthServlet extends HttpServlet {

    private UserDAO userDAO;
    private RegistrationRequestDAO registrationRequestDAO;
    private NotificationService notificationService;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        registrationRequestDAO = new RegistrationRequestDAO();
        notificationService = new NotificationService();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        switch (path) {
            case "/logout":
                req.getSession().invalidate();
                resp.sendRedirect("index.jsp");
                break;
            case "/login":
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                break;
            case "/register":
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                break;
            default:
                resp.sendRedirect("index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/login".equals(path)) {
            handleLogin(req, resp);
        } else if ("/register".equals(path)) {
            handleRegister(req, resp);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        User user = userDAO.findByEmail(email);

        if (user != null && user.getPassword().equals(password)) {
            HttpSession session = req.getSession();
            session.setAttribute("user", user);

            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect("admin/dashboard");
            } else if ("ENTERPRISE".equals(user.getRole())) {
                resp.sendRedirect("enterprise/dashboard");
            } else {
                resp.sendRedirect("candidate/profile");
            }
        } else {
            req.setAttribute("error", "Email ou mot de passe invalide");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String type = req.getParameter("type");
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String phone = req.getParameter("phone");
        String address = req.getParameter("address");

        try {
            // Créer une demande d'inscription au lieu de créer directement l'utilisateur
            RegistrationRequest registrationRequest = new RegistrationRequest(
                name, email, password, phone, type, address
            );

            registrationRequestDAO.save(registrationRequest);

            // Notifier l'admin
            notificationService.notifyAdminNewRegistration(registrationRequest);

            // Rediriger avec message de succès
            resp.sendRedirect("login?pending=true");
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Échec de l'inscription: " + e.getMessage());
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
}