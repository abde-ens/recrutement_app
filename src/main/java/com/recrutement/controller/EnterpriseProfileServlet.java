package com.recrutement.controller;

import com.recrutement.dao.UserDAO;
import com.recrutement.model.Candidate;
import com.recrutement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/enterprise/candidate/profile")
public class EnterpriseProfileServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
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

        try {
            String candidateIdStr = req.getParameter("id");
            if (candidateIdStr == null || candidateIdStr.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/applications");
                return;
            }

            Long candidateId = Long.parseLong(candidateIdStr);
            Candidate candidate = (Candidate) userDAO.findById(candidateId);

            if (candidate == null) {
                resp.sendRedirect(req.getContextPath() + "/enterprise/applications");
                return;
            }

            req.setAttribute("candidate", candidate);
            req.getRequestDispatcher("/views/enterprise/candidate-profile.jsp")
                    .forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/applications");
        }
    }
}