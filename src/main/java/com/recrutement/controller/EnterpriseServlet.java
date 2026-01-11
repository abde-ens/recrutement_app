package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.OfferDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Application;
import com.recrutement.model.Enterprise;
import com.recrutement.model.JobOffer;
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
        "/enterprise/dashboard",
        "/enterprise/offer",
        "/enterprise/search",
        "/enterprise/applications"
})
public class EnterpriseServlet extends HttpServlet {

    private OfferDAO offerDAO;
    private UserDAO userDAO;
    private ApplicationDAO applicationDAO;

    @Override
    public void init() {
        offerDAO = new OfferDAO();
        userDAO = new UserDAO();
        applicationDAO = new ApplicationDAO();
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

        try {
            if ("/enterprise/dashboard".equals(path)) {

                // 1️⃣ Load offers
                List<JobOffer> myOffers = offerDAO.findByEnterpriseId(user.getId());

                // 2️⃣ Compute statistics SAFELY (while Hibernate session is open)
                int totalApplications = 0;
                int pendingApplications = 0;

                for (JobOffer offer : myOffers) {
                    // Fetch applications for each offer
                    List<Application> applications = applicationDAO.findByOfferId(offer.getId());

                    int appCount = applications.size();
                    totalApplications += appCount;

                    // Count pending applications
                    for (Application app : applications) {
                        if ("EN_ATTENTE".equals(app.getStatus())) {
                            pendingApplications++;
                        }
                    }

                    // ✅ Store the count in the transient field
                    offer.setApplicationCount(appCount);
                }

                // 3️⃣ Send computed data to JSP
                req.setAttribute("myOffers", myOffers);
                req.setAttribute("totalApplications", totalApplications);
                req.setAttribute("pendingApplications", pendingApplications);

                req.getRequestDispatcher("/views/enterprise/dashboard.jsp")
                        .forward(req, resp);

            } else if ("/enterprise/offer".equals(path)) {

                req.getRequestDispatcher("/views/enterprise/create-offer.jsp")
                        .forward(req, resp);

            } else if ("/enterprise/search".equals(path)) {

                req.setAttribute("candidates", userDAO.findAllCandidates());
                req.getRequestDispatcher("/views/enterprise/search.jsp")
                        .forward(req, resp);

            } else if ("/enterprise/applications".equals(path)) {

                List<Application> applications =
                        applicationDAO.findByEnterpriseId(user.getId());
                req.setAttribute("applications", applications);

                req.getRequestDispatcher("/views/enterprise/applications.jsp")
                        .forward(req, resp);
            }

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Une erreur s'est produite : " + e.getMessage());
            req.getRequestDispatcher("/views/enterprise/dashboard.jsp")
                    .forward(req, resp);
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

        if ("/enterprise/offer".equals(req.getServletPath())) {
            try {
                String title = req.getParameter("title");
                String description = req.getParameter("description");
                String contractType = req.getParameter("contractType");
                String location = req.getParameter("location");

                Enterprise enterprise = (Enterprise) userDAO.findById(user.getId());

                JobOffer offer = new JobOffer(
                        title, description, contractType, location, enterprise
                );

                offerDAO.save(offer);

                resp.sendRedirect(
                        req.getContextPath() + "/enterprise/dashboard?offerCreated=true"
                );

            } catch (Exception e) {
                e.printStackTrace();
                req.setAttribute("error",
                        "Erreur lors de la création de l'offre : " + e.getMessage());
                req.getRequestDispatcher("/views/enterprise/create-offer.jsp")
                        .forward(req, resp);
            }
        }
    }
}