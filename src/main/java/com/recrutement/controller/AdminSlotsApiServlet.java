package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.InterviewDAO;
import com.recrutement.model.Application;
import com.recrutement.model.InterviewSlot;
import com.recrutement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet("/admin/slots/available")
public class AdminSlotsApiServlet extends HttpServlet {

    private ApplicationDAO applicationDAO;
    private InterviewDAO interviewDAO;

    @Override
    public void init() throws ServletException {
        applicationDAO = new ApplicationDAO();
        interviewDAO = new InterviewDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User admin = (User) session.getAttribute("user");

        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        try {
            Long applicationId = Long.parseLong(req.getParameter("applicationId"));
            Application application = applicationDAO.findById(applicationId);
            
            if (application == null) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            Long enterpriseId = application.getJobOffer().getEnterprise().getId();
            List<InterviewSlot> slots = interviewDAO.findAvailableSlotsByEnterprise(enterpriseId);
            
            // Générer le JSON
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            
            PrintWriter out = resp.getWriter();
            out.write("[");
            
            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");
            
            for (int i = 0; i < slots.size(); i++) {
                InterviewSlot slot = slots.get(i);
                
                if (i > 0) {
                    out.write(",");
                }
                
                out.write("{");
                out.write("\"id\": " + slot.getId() + ",");
                out.write("\"startDate\": \"" + slot.getStartTime().format(dateFormatter) + "\",");
                out.write("\"startTime\": \"" + slot.getStartTime().format(timeFormatter) + "\",");
                out.write("\"endTime\": \"" + slot.getEndTime().format(timeFormatter) + "\"");
                out.write("}");
            }
            
            out.write("]");
            out.flush();
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}