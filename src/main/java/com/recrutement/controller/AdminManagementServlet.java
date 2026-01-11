package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.OfferDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(urlPatterns = {
    "/admin/user/delete",
    "/admin/offer/delete",
    "/admin/enterprises",
    "/admin/candidates",
    "/admin/offers",
    "/admin/applications"
})
public class AdminManagementServlet extends HttpServlet {

    private UserDAO userDAO;
    private OfferDAO offerDAO;
    private ApplicationDAO applicationDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        offerDAO = new OfferDAO();
        applicationDAO = new ApplicationDAO();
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

        try {
            if ("/admin/enterprises".equals(path)) {
                req.setAttribute("enterprises", userDAO.findAllEnterprises());
                req.getRequestDispatcher("/views/admin/enterprises.jsp").forward(req, resp);
                
            } else if ("/admin/candidates".equals(path)) {
                req.setAttribute("candidates", userDAO.findAllCandidates());
                req.getRequestDispatcher("/views/admin/candidates.jsp").forward(req, resp);
                
            } else if ("/admin/offers".equals(path)) {
                req.setAttribute("offers", offerDAO.findAll());
                req.getRequestDispatcher("/views/admin/offers.jsp").forward(req, resp);
                
            } else if ("/admin/applications".equals(path)) {
                req.setAttribute("applications", applicationDAO.findAll());
                req.getRequestDispatcher("/views/admin/applications.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Erreur lors du chargement des données: " + e.getMessage());
            req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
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
            if ("/admin/user/delete".equals(path)) {
                Long userId = Long.parseLong(req.getParameter("id"));
                userDAO.delete(userId);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=userDeleted");
                
            } else if ("/admin/offer/delete".equals(path)) {
                Long offerId = Long.parseLong(req.getParameter("id"));
                offerDAO.delete(offerId);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=offerDeleted");
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=deleteFailed");
        }
    }
}