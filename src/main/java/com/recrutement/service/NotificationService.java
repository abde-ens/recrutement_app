package com.recrutement.service;

import com.recrutement.dao.NotificationDAO;
import com.recrutement.dao.UserDAO;
import com.recrutement.model.*;

import java.time.format.DateTimeFormatter;
import java.util.List;

public class NotificationService {

    private final NotificationDAO notificationDAO;
    private final UserDAO userDAO;
    private final EmailService emailService; // ✅ AJOUT

    public NotificationService() {
        this.notificationDAO = new NotificationDAO();
        this.userDAO = new UserDAO();
        this.emailService = new EmailService(); // ✅ AJOUT
    }

    /**
     * Notifier l'entreprise d'une nouvelle candidature (anonyme)
     */
    public void notifyNewApplication(Application application) {
        try {
            User enterprise = application.getJobOffer().getEnterprise();

            String message = String.format(
                    "Nouvelle candidature anonyme pour le poste '%s'. En attente de validation par l'administrateur.",
                    application.getJobOffer().getTitle());

            Notification notification = new Notification(
                    enterprise,
                    message,
                    "APPLICATION",
                    application.getId(),
                    "/enterprise/applications");

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'entreprise que l'admin a validé la candidature
     */
    public void notifyEnterpriseApplicationValidated(Application application) {
        try {
            User enterprise = application.getJobOffer().getEnterprise();

            String message = String.format(
                    "✅ Candidature validée : %s a postulé pour '%s'. Vous pouvez maintenant consulter son profil complet.",
                    application.getCandidate().getName(),
                    application.getJobOffer().getTitle());

            Notification notification = new Notification(
                    enterprise,
                    message,
                    "SYSTEM",
                    application.getId(),
                    "/enterprise/applications");

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * ✅ MODIFIÉ : Notifier le candidat du changement de statut + EMAIL si accepté
     */
    public void notifyApplicationStatusChange(Application application, String oldStatus) {
        try {
            User candidate = application.getCandidate();

            String statusText = getStatusText(application.getStatus());

            String message = String.format(
                    "Votre candidature pour '%s' chez %s a été %s",
                    application.getJobOffer().getTitle(),
                    application.getJobOffer().getEnterprise().getName(),
                    statusText);

            Notification notification = new Notification(
                    candidate,
                    message,
                    "STATUS_CHANGE",
                    application.getId(),
                    "/candidate/applications");

            notificationDAO.save(notification);

            // ✅ ENVOI EMAIL SI ACCEPTÉE
            if ("ACCEPTEE".equals(application.getStatus())) {
                emailService.sendApplicationAcceptedEmail(
                        candidate.getEmail(),
                        candidate.getName(),
                        application.getJobOffer().getEnterprise().getName(),
                        application.getJobOffer().getTitle());
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'admin qu'une candidature a été acceptée
     */
    public void notifyAdminToRequestInterviewSlot(Application application) {
        try {
            List<User> admins = userDAO.findAllAdmins();

            for (User admin : admins) {
                String message = String.format(
                        "🎉 %s a accepté la candidature de %s pour '%s'. " +
                                "Veuillez demander à l'entreprise de définir un créneau d'entretien.",
                        application.getJobOffer().getEnterprise().getName(),
                        application.getCandidate().getName(),
                        application.getJobOffer().getTitle());

                Notification notification = new Notification(
                        admin,
                        message,
                        "SYSTEM",
                        application.getId(),
                        "/admin/interviews/request-slot");

                notificationDAO.save(notification);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'entreprise qu'elle doit définir un créneau
     */
    public void notifyEnterpriseToDefineSlot(Application application) {
        try {
            User enterprise = application.getJobOffer().getEnterprise();

            String message = String.format(
                    "📅 L'administrateur vous demande de définir un créneau d'entretien pour %s (poste '%s'). " +
                            "Veuillez vous rendre sur la page 'Planifier entretiens'.",
                    application.getCandidate().getName(),
                    application.getJobOffer().getTitle());

            Notification notification = new Notification(
                    enterprise,
                    message,
                    "SYSTEM",
                    application.getId(),
                    "/enterprise/accepted-applications");

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'admin que l'entreprise a défini un créneau
     */
    public void notifyAdminInterviewSlotDefined(Interview interview) {
        try {
            List<User> admins = userDAO.findAllAdmins();

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy à HH:mm");
            String dateTime = interview.getInterviewSlot().getStartTime().format(formatter);

            for (User admin : admins) {
                String message = String.format(
                        "✅ %s a défini un créneau d'entretien avec %s pour '%s' le %s. " +
                                "Veuillez valider et informer le candidat.",
                        interview.getApplication().getJobOffer().getEnterprise().getName(),
                        interview.getApplication().getCandidate().getName(),
                        interview.getApplication().getJobOffer().getTitle(),
                        dateTime);

                Notification notification = new Notification(
                        admin,
                        message,
                        "SYSTEM",
                        interview.getId(),
                        "/admin/interviews/pending");

                notificationDAO.save(notification);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * ✅ MODIFIÉ : Notifier le candidat d'un entretien planifié + EMAIL
     */
    public void notifyInterviewScheduled(Interview interview) {
        try {
            User candidate = interview.getApplication().getCandidate();

            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");

            String date = interview.getInterviewSlot().getStartTime().format(dateFormatter);
            String startTime = interview.getInterviewSlot().getStartTime().format(timeFormatter);
            String endTime = interview.getInterviewSlot().getEndTime().format(timeFormatter);

            String message = String.format(
                    "🎯 Entretien confirmé pour '%s' chez %s\n" +
                            "📅 Date : %s\n" +
                            "⏰ Heure : %s - %s\n\n" +
                            "L'entreprise vous contactera pour l'entretien vidéo.",
                    interview.getApplication().getJobOffer().getTitle(),
                    interview.getApplication().getJobOffer().getEnterprise().getName(),
                    date,
                    startTime,
                    endTime);

            Notification notification = new Notification(
                    candidate,
                    message,
                    "SYSTEM",
                    interview.getId(),
                    "/candidate/interviews");

            notificationDAO.save(notification);

            // ✅ ENVOI EMAIL D'ENTRETIEN
            // Note: Agora channel name is used instead of meet link
            emailService.sendInterviewEmail(
                    candidate.getEmail(),
                    candidate.getName(),
                    interview.getApplication().getJobOffer().getEnterprise().getName(),
                    interview.getApplication().getJobOffer().getTitle(),
                    date,
                    startTime + " - " + endTime,
                    "Vous pourrez rejoindre l'appel vidéo depuis votre espace candidat");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'entreprise de l'entretien planifié
     */
    public void notifyEnterpriseInterviewScheduled(Interview interview) {
        try {
            User enterprise = interview.getApplication().getJobOffer().getEnterprise();

            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");

            String date = interview.getInterviewSlot().getStartTime().format(dateFormatter);
            String startTime = interview.getInterviewSlot().getStartTime().format(timeFormatter);
            String endTime = interview.getInterviewSlot().getEndTime().format(timeFormatter);

            String message = String.format(
                    "📅 Entretien planifié avec %s pour '%s'\n" +
                            "Date : %s\n" +
                            "Heure : %s - %s\n" +
                            "Le candidat a été informé.",
                    interview.getApplication().getCandidate().getName(),
                    interview.getApplication().getJobOffer().getTitle(),
                    date,
                    startTime,
                    endTime);

            Notification notification = new Notification(
                    enterprise,
                    message,
                    "SYSTEM",
                    interview.getId(),
                    "/enterprise/interviews");

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'entreprise que l'entretien est confirmé
     */
    public void notifyEnterpriseInterviewConfirmed(Interview interview) {
        try {
            User enterprise = interview.getApplication().getJobOffer().getEnterprise();

            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");

            String date = interview.getInterviewSlot().getStartTime().format(dateFormatter);
            String startTime = interview.getInterviewSlot().getStartTime().format(timeFormatter);
            String endTime = interview.getInterviewSlot().getEndTime().format(timeFormatter);

            String message = String.format(
                    "✅ L'entretien avec %s pour '%s' a été confirmé\n" +
                            "📅 Date : %s\n" +
                            "⏰ Heure : %s - %s",
                    interview.getApplication().getCandidate().getName(),
                    interview.getApplication().getJobOffer().getTitle(),
                    date,
                    startTime,
                    endTime);

            Notification notification = new Notification(
                    enterprise,
                    message,
                    "SYSTEM",
                    interview.getId(),
                    "/enterprise/interviews");

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'admin d'une nouvelle demande d'inscription
     */
    public void notifyAdminNewRegistration(RegistrationRequest request) {
        try {
            List<User> admins = userDAO.findAllAdmins();

            for (User admin : admins) {
                String message = String.format(
                        "Nouvelle demande d'inscription : %s (%s) souhaite créer un compte %s",
                        request.getName(),
                        request.getEmail(),
                        request.getAccountType());

                Notification notification = new Notification(
                        admin,
                        message,
                        "SYSTEM",
                        request.getId(),
                        "/admin/dashboard");

                notificationDAO.save(notification);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier l'admin d'une nouvelle candidature
     */
    public void notifyAdminNewApplication(Application application) {
        try {
            List<User> admins = userDAO.findAllAdmins();

            for (User admin : admins) {
                String message = String.format(
                        "📝 Nouvelle candidature à valider : %s a postulé pour '%s' chez %s",
                        application.getCandidate().getName(),
                        application.getJobOffer().getTitle(),
                        application.getJobOffer().getEnterprise().getName());

                Notification notification = new Notification(
                        admin,
                        message,
                        "SYSTEM",
                        application.getId(),
                        "/admin/application/pending");

                notificationDAO.save(notification);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Créer une notification système
     */
    public void createSystemNotification(User user, String message) {
        try {
            Notification notification = new Notification(user, message, "SYSTEM");
            notificationDAO.save(notification);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier les admins d'un nouveau message en attente
     */
    public void notifyAdminNewMessage(com.recrutement.model.Message message) {
        try {
            List<User> admins = userDAO.findAllAdmins();

            for (User admin : admins) {
                String notifMessage = String.format(
                        "💬 Nouveau message en attente de validation : %s → %s",
                        message.getSender().getName(),
                        message.getReceiver().getName());

                Notification notification = new Notification(
                        admin,
                        notifMessage,
                        "SYSTEM",
                        message.getId(),
                        "/admin/messages/pending");

                notificationDAO.save(notification);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Notifier le destinataire d'un nouveau message
     */
    public void notifyNewMessage(com.recrutement.model.Message message) {
        try {
            String notifMessage = String.format(
                    "💬 Nouveau message de %s concernant '%s'",
                    message.getSender().getName(),
                    message.getApplication().getJobOffer().getTitle());

            Notification notification = new Notification(
                    message.getReceiver(),
                    notifMessage,
                    "SYSTEM",
                    message.getApplication().getId(),
                    "/messages?applicationId=" + message.getApplication().getId());

            notificationDAO.save(notification);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Convertir le statut en texte
     */
    private String getStatusText(String status) {
        switch (status) {
            case "ACCEPTEE":
                return "acceptée ✓";
            case "REFUSEE":
                return "refusée";
            case "EN_ATTENTE":
                return "en attente d'examen";
            default:
                return "mise à jour";
        }
    }
}