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

@WebServlet(urlPatterns = {"/admin/dashboard"})
public class AdminServlet extends HttpServlet {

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
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"ADMIN".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        req.setAttribute("candidates", userDAO.findAllCandidates());
        req.setAttribute("enterprises", userDAO.findAllEnterprises());
        req.setAttribute("offers", offerDAO.findAll());
        req.setAttribute("applications", applicationDAO.findAll());

        req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
    }
}