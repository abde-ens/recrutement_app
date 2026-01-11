package com.recrutement.controller;

import com.recrutement.dao.OfferDAO;
import com.recrutement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(urlPatterns = {"/offer/delete"})
public class OfferServlet extends HttpServlet {

    private OfferDAO offerDAO;

    @Override
    public void init() throws ServletException {
        offerDAO = new OfferDAO();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/offer/delete".equals(path)) {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                Long id = Long.parseLong(idStr);
                offerDAO.delete(id);
            }

            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?success=offreeSupprimee");
            } else {
                resp.sendRedirect(req.getContextPath() + "/enterprise/dashboard?success=offreSupprimee");
            }
        }
    }
}