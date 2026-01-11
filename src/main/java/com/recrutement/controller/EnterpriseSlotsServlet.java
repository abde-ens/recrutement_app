package com.recrutement.controller;

import com.recrutement.dao.InterviewDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Enterprise;
import com.recrutement.model.InterviewSlot;
import com.recrutement.model.User;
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
    "/enterprise/slots",
    "/enterprise/slot/add",
    "/enterprise/slot/delete"
})
public class EnterpriseSlotsServlet extends HttpServlet {

    private InterviewDAO interviewDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        interviewDAO = new InterviewDAO();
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

        String path = req.getServletPath();

        if ("/enterprise/slots".equals(path)) {
            handleViewSlots(req, resp, user);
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

        try {
            if ("/enterprise/slot/add".equals(path)) {
                handleAddSlot(req, resp, user);
            } else if ("/enterprise/slot/delete".equals(path)) {
                handleDeleteSlot(req, resp, user);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/slots?error=failed");
        }
    }

    /**
     * Afficher les créneaux de l'entreprise
     */
    private void handleViewSlots(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws ServletException, IOException {
        
        try {
            List<InterviewSlot> availableSlots = interviewDAO.findAvailableSlotsByEnterprise(user.getId());
            
            req.setAttribute("slots", availableSlots);
            req.getRequestDispatcher("/views/enterprise/slots.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/enterprise/dashboard?error=loadFailed");
        }
    }

    /**
     * Ajouter un créneau d'entretien
     */
    private void handleAddSlot(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        String startTimeStr = req.getParameter("startTime");
        String endTimeStr = req.getParameter("endTime");
        
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
        LocalDateTime startTime = LocalDateTime.parse(startTimeStr, formatter);
        LocalDateTime endTime = LocalDateTime.parse(endTimeStr, formatter);
        
        // Vérifier que le créneau est dans le futur
        if (startTime.isBefore(LocalDateTime.now())) {
            resp.sendRedirect(req.getContextPath() + "/enterprise/slots?error=pasttime");
            return;
        }
        
        // Vérifier que la fin est après le début
        if (endTime.isBefore(startTime) || endTime.equals(startTime)) {
            resp.sendRedirect(req.getContextPath() + "/enterprise/slots?error=invalidtime");
            return;
        }
        
        Enterprise enterprise = (Enterprise) userDAO.findById(user.getId());
        InterviewSlot slot = new InterviewSlot(enterprise, startTime, endTime);
        
        interviewDAO.saveSlot(slot);
        
        resp.sendRedirect(req.getContextPath() + "/enterprise/slots?success=added");
    }

    /**
     * Supprimer un créneau d'entretien
     */
    private void handleDeleteSlot(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        Long slotId = Long.parseLong(req.getParameter("id"));
        InterviewSlot slot = interviewDAO.findSlotById(slotId);
        
        if (slot == null || !slot.getEnterprise().getId().equals(user.getId())) {
            resp.sendRedirect(req.getContextPath() + "/enterprise/slots?error=unauthorized");
            return;
        }
        
        // Vérifier que le créneau n'est pas utilisé
        if (!slot.isAvailable()) {
            resp.sendRedirect(req.getContextPath() + "/enterprise/slots?error=inuse");
            return;
        }
        
        interviewDAO.deleteSlot(slotId);
        
        resp.sendRedirect(req.getContextPath() + "/enterprise/slots?success=deleted");
    }
}