package com.recrutement.controller;

import com.recrutement.dao.NotificationDAO;
import com.recrutement.model.Notification;
import com.recrutement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {
    "/notifications",
    "/notifications/count",
    "/notifications/markread",
    "/notifications/markallread"
})
public class NotificationServlet extends HttpServlet {

    private NotificationDAO notificationDAO;

    @Override
    public void init() throws ServletException {
        notificationDAO = new NotificationDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/notifications/count".equals(path)) {
            handleGetCount(req, resp, user);
        } else if ("/notifications".equals(path)) {
            handleGetNotifications(req, resp, user);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();

        if ("/notifications/markread".equals(path)) {
            handleMarkAsRead(req, resp);
        } else if ("/notifications/markallread".equals(path)) {
            handleMarkAllAsRead(req, resp, user);
        }
    }

    /**
     * Récupérer le nombre de notifications non lues (pour AJAX)
     */
    private void handleGetCount(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        
        try {
            long count = notificationDAO.countUnreadByUserId(user.getId());
            resp.getWriter().write("{\"count\": " + count + "}");
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"count\": 0}");
        }
    }

    /**
     * Afficher toutes les notifications
     */
    private void handleGetNotifications(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws ServletException, IOException {
        
        try {
            List<Notification> notifications = notificationDAO.findByUserId(user.getId());
            long unreadCount = notificationDAO.countUnreadByUserId(user.getId());
            
            req.setAttribute("notifications", notifications);
            req.setAttribute("unreadCount", unreadCount);
            
            // Déterminer la vue en fonction du rôle
            String viewPath = "/views/notifications.jsp";
            req.getRequestDispatcher(viewPath).forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
        }
    }

    /**
     * Marquer une notification comme lue
     */
    private void handleMarkAsRead(HttpServletRequest req, HttpServletResponse resp) 
            throws IOException {
        
        try {
            Long notificationId = Long.parseLong(req.getParameter("id"));
            notificationDAO.markAsRead(notificationId);
            
            // Récupérer l'URL de redirection si présente
            String redirectUrl = req.getParameter("redirect");
            if (redirectUrl != null && !redirectUrl.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + redirectUrl);
            } else {
                resp.sendRedirect(req.getContextPath() + "/notifications");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/notifications");
        }
    }

    /**
     * Marquer toutes les notifications comme lues
     */
    private void handleMarkAllAsRead(HttpServletRequest req, HttpServletResponse resp, User user) 
            throws IOException {
        
        try {
            notificationDAO.markAllAsRead(user.getId());
            resp.sendRedirect(req.getContextPath() + "/notifications?success=allread");
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/notifications?error=failed");
        }
    }
}