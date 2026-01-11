package com.recrutement.controller;

import com.recrutement.dao.ApplicationDAO;
import com.recrutement.dao.OfferDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.Application;
import com.recrutement.model.Candidate;
import com.recrutement.model.JobOffer;
import com.recrutement.model.User;
import com.recrutement.service.MatchingService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.UUID;

@WebServlet(urlPatterns = {"/candidate/profile", "/candidate/offers", "/candidate/applications"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1 MB
    maxFileSize = 1024 * 1024 * 5,      // 5 MB
    maxRequestSize = 1024 * 1024 * 10   // 10 MB
)
public class CandidateServlet extends HttpServlet {

    private UserDAO userDAO;
    private OfferDAO offerDAO;
    private ApplicationDAO applicationDAO;
    private MatchingService matchingService;

    private static final String UPLOAD_DIR = "uploads/cv";

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        offerDAO = new OfferDAO();
        applicationDAO = new ApplicationDAO();
        matchingService = new MatchingService();

        // Créer le dossier d'upload s'il n'existe pas
        String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"CANDIDATE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        
        if ("/candidate/profile".equals(path)) {
            User updatedUser = userDAO.findById(user.getId());
            session.setAttribute("user", updatedUser);
            req.getRequestDispatcher("/views/candidate/profile.jsp").forward(req, resp);
        } else if ("/candidate/offers".equals(path)) {
            List<JobOffer> offers = offerDAO.findAll();
            Candidate candidate = (Candidate) userDAO.findById(user.getId());

            req.setAttribute("offers", offers);
            req.setAttribute("candidate", candidate);
            req.setAttribute("matchingService", matchingService);
            req.setAttribute("applicationDAO", applicationDAO);

            req.getRequestDispatcher("/views/candidate/offers.jsp").forward(req, resp);
        } else if ("/candidate/applications".equals(path)) {
            List<Application> applications = applicationDAO.findByCandidateId(user.getId());
            req.setAttribute("applications", applications);
            req.getRequestDispatcher("/views/candidate/applications.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null || !"CANDIDATE".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getServletPath();
        if ("/candidate/profile".equals(path)) {
            String title = req.getParameter("title");
            String skills = req.getParameter("skills");
            String name = req.getParameter("name");
            String phone = req.getParameter("phone");

            Candidate candidate = (Candidate) userDAO.findById(user.getId());
            candidate.setName(name);
            candidate.setPhoneNumber(phone);
            candidate.setTitle(title);
            candidate.setSkills(skills);
            String diplomas = req.getParameter("diplomas");
            candidate.setDiplomas(diplomas);
            // Gestion de l'upload du CV
            Part filePart = req.getPart("cvFile");
            if (filePart != null && filePart.getSize() > 0) {
                String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                String fileExtension = fileName.substring(fileName.lastIndexOf("."));
                
                if (!fileExtension.equalsIgnoreCase(".pdf")) {
                    req.setAttribute("error", "Seuls les fichiers PDF sont acceptés");
                    req.getRequestDispatcher("/views/candidate/profile.jsp").forward(req, resp);
                    return;
                }

                String uniqueFileName = UUID.randomUUID().toString() + fileExtension;
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
                String filePath = uploadPath + File.separator + uniqueFileName;

                Files.copy(filePart.getInputStream(), Paths.get(filePath), StandardCopyOption.REPLACE_EXISTING);

                candidate.setCvUrl(UPLOAD_DIR + "/" + uniqueFileName);
            } else if (req.getParameter("cvUrl") != null && !req.getParameter("cvUrl").isEmpty()) {
                candidate.setCvUrl(req.getParameter("cvUrl"));
            }

            userDAO.update(candidate);
            session.setAttribute("user", candidate);

            resp.sendRedirect(req.getContextPath() + "/candidate/profile?updated=true");
        }
    }
}