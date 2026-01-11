package com.recrutement.service;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;
import java.time.format.DateTimeFormatter;

/**
 * Service d'envoi d'emails pour les notifications importantes
 */
public class EmailService {
    
    // ⚙️ CONFIGURATION GMAIL
    private static final String SMTP_HOST = "smtp.ethereal.email";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "natalia68@ethereal.email"; // ✅ À REMPLACER
    private static final String EMAIL_PASSWORD = "HvEjURxRNQtjSJdAqg";     // ✅ À REMPLACER
    private static final String FROM_EMAIL = "abbjk@gmail.com";      // ✅ À REMPLACER
    private static final String FROM_NAME = "Recrutement Pro - Administration";
    
    /**
     * Envoyer un email d'entretien planifié au candidat
     */
    public void sendInterviewEmail(String toEmail, String candidateName, 
                                   String entrepriseName, String posteTitle,
                                   String interviewDate, String interviewTime,
                                   String meetLink) {
        try {
            String subject = "🎯 Entretien confirmé - " + posteTitle;
            
            String htmlContent = buildInterviewEmailHtml(
                candidateName, entrepriseName, posteTitle, 
                interviewDate, interviewTime, meetLink
            );
            
            sendEmail(toEmail, subject, htmlContent);
            
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Erreur lors de l'envoi de l'email d'entretien : " + e.getMessage());
        }
    }
    
    /**
     * Envoyer un email de candidature acceptée
     */
    public void sendApplicationAcceptedEmail(String toEmail, String candidateName,
                                            String entrepriseName, String posteTitle) {
        try {
            String subject = "✅ Candidature acceptée - " + posteTitle;
            
            String htmlContent = buildAcceptedEmailHtml(
                candidateName, entrepriseName, posteTitle
            );
            
            sendEmail(toEmail, subject, htmlContent);
            
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Erreur lors de l'envoi de l'email d'acceptation : " + e.getMessage());
        }
    }
    
    /**
     * Méthode générique d'envoi d'email
     */
    private void sendEmail(String toEmail, String subject, String htmlContent) throws Exception {
        
        // Configuration des propriétés SMTP
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.ssl.trust", SMTP_HOST);
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        
        // Authentification
        Authenticator auth = new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        };
        
        // Création de la session
        Session session = Session.getInstance(props, auth);
        
        try {
            // Création du message
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(FROM_EMAIL, FROM_NAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject(subject);
            
            // Contenu HTML
            message.setContent(htmlContent, "text/html; charset=utf-8");
            
            // Envoi
            Transport.send(message);
            
            System.out.println("✅ Email envoyé avec succès à : " + toEmail);
            
        } catch (MessagingException e) {
            throw new Exception("Erreur lors de l'envoi de l'email", e);
        }
    }
    
    /**
     * Template HTML pour email d'entretien
     */
    private String buildInterviewEmailHtml(String candidateName, String entrepriseName,
                                          String posteTitle, String interviewDate,
                                          String interviewTime, String meetLink) {
        return "<!DOCTYPE html>" +
            "<html>" +
            "<head>" +
            "    <meta charset='UTF-8'>" +
            "    <style>" +
            "        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }" +
            "        .container { max-width: 600px; margin: 0 auto; padding: 20px; }" +
            "        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }" +
            "        .content { background: #f8f9fa; padding: 30px; border-radius: 0 0 10px 10px; }" +
            "        .info-box { background: white; padding: 20px; margin: 20px 0; border-radius: 5px; border-left: 4px solid #667eea; }" +
            "        .button { display: inline-block; padding: 12px 30px; background: #667eea; color: white; text-decoration: none; border-radius: 5px; margin: 20px 0; }" +
            "        .footer { text-align: center; padding: 20px; color: #666; font-size: 14px; }" +
            "    </style>" +
            "</head>" +
            "<body>" +
            "    <div class='container'>" +
            "        <div class='header'>" +
            "            <h1>🎯 Entretien Confirmé</h1>" +
            "        </div>" +
            "        <div class='content'>" +
            "            <p>Bonjour <strong>" + candidateName + "</strong>,</p>" +
            "            <p>Nous avons le plaisir de vous informer que votre entretien pour le poste de <strong>" + posteTitle + "</strong> chez <strong>" + entrepriseName + "</strong> a été confirmé !</p>" +
            "            <div class='info-box'>" +
            "                <h3 style='margin-top: 0; color: #667eea;'>📅 Détails de l'entretien</h3>" +
            "                <p><strong>📍 Entreprise :</strong> " + entrepriseName + "</p>" +
            "                <p><strong>💼 Poste :</strong> " + posteTitle + "</p>" +
            "                <p><strong>📅 Date :</strong> " + interviewDate + "</p>" +
            "                <p><strong>⏰ Heure :</strong> " + interviewTime + "</p>" +
            "            </div>" +
            "            <div style='text-align: center;'>" +
            "                <p><strong>L'entreprise vous contactera par appel vidéo à l'heure indiquée.</strong></p>" +
            "                <p style='color: #666; font-size: 14px;'>Assurez-vous d'être disponible et prêt pour l'entretien.</p>" +
            "            </div>" +
            "            <div class='info-box' style='background: #fff3cd; border-left-color: #ffc107;'>" +
            "                <h4 style='margin-top: 0;'>💡 Conseils pour votre entretien</h4>" +
            "                <ul>" +
            "                    <li>Préparez vos réponses sur votre parcours et vos motivations</li>" +
            "                    <li>Renseignez-vous sur l'entreprise</li>" +
            "                    <li>Préparez des questions à poser au recruteur</li>" +
            "                    <li>Soyez à l'heure et professionnel</li>" +
            "                </ul>" +
            "            </div>" +
            "            <p>Bonne chance pour votre entretien !</p>" +
            "            <p>Cordialement,<br><strong>L'équipe Recrutement Pro</strong></p>" +
            "        </div>" +
            "        <div class='footer'>" +
            "            <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>" +
            "            <p>© 2025 Recrutement Pro - Tous droits réservés</p>" +
            "        </div>" +
            "    </div>" +
            "</body>" +
            "</html>";
    }
    
    /**
     * Template HTML pour email d'acceptation
     */
    private String buildAcceptedEmailHtml(String candidateName, String entrepriseName, String posteTitle) {
        return "<!DOCTYPE html>" +
            "<html>" +
            "<head>" +
            "    <meta charset='UTF-8'>" +
            "    <style>" +
            "        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }" +
            "        .container { max-width: 600px; margin: 0 auto; padding: 20px; }" +
            "        .header { background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }" +
            "        .content { background: #f8f9fa; padding: 30px; border-radius: 0 0 10px 10px; }" +
            "        .info-box { background: white; padding: 20px; margin: 20px 0; border-radius: 5px; border-left: 4px solid #38ef7d; }" +
            "        .footer { text-align: center; padding: 20px; color: #666; font-size: 14px; }" +
            "    </style>" +
            "</head>" +
            "<body>" +
            "    <div class='container'>" +
            "        <div class='header'>" +
            "            <h1>✅ Félicitations !</h1>" +
            "        </div>" +
            "        <div class='content'>" +
            "            <p>Bonjour <strong>" + candidateName + "</strong>,</p>" +
            "            <p>Nous sommes ravis de vous informer que <strong>" + entrepriseName + "</strong> a accepté votre candidature pour le poste de <strong>" + posteTitle + "</strong> !</p>" +
            "            <div class='info-box'>" +
            "                <h3 style='margin-top: 0; color: #38ef7d;'>🎉 Prochaines étapes</h3>" +
            "                <p>L'entreprise va prendre contact avec vous prochainement pour planifier un entretien.</p>" +
            "                <p>Vous recevrez un email avec les détails de l'entretien dès qu'il sera confirmé.</p>" +
            "            </div>" +
            "            <p>Félicitations encore et bonne chance pour la suite du processus de recrutement !</p>" +
            "            <p>Cordialement,<br><strong>L'équipe Recrutement Pro</strong></p>" +
            "        </div>" +
            "        <div class='footer'>" +
            "            <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>" +
            "            <p>© 2025 Recrutement Pro - Tous droits réservés</p>" +
            "        </div>" +
            "    </div>" +
            "</body>" +
            "</html>";
    }
    
    /**
     * Tester la configuration email
     */
    public boolean testEmailConfiguration() {
        try {
            sendEmail(
                FROM_EMAIL, 
                "Test Configuration Email - Recrutement Pro",
                "<h1>Test réussi !</h1><p>La configuration email fonctionne correctement.</p>"
            );
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}