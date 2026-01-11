package com.recrutement.model;

import jakarta.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "applications")
public class Application implements Serializable {
    
    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "candidate_id", nullable = false)
    private Candidate candidate;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "job_offer_id", nullable = false)
    private JobOffer jobOffer;

    @Column(name = "application_date", nullable = false)
    private LocalDateTime applicationDate;

    @Column(length = 20)
    private String status; // EN_ATTENTE, ACCEPTEE, REFUSEE

    @Lob
    @Column(name = "cover_letter", columnDefinition = "TEXT")
    private String coverLetter;

    // ✅ NOUVEAUX CHAMPS POUR L'ANONYMISATION ET VALIDATION
    @Column(name = "admin_validated")
    private boolean adminValidated; // L'admin a-t-il validé cette candidature ?

    @Column(name = "validated_at")
    private LocalDateTime validatedAt;

    @Column(name = "validated_by")
    private Long validatedBy; // ID de l'admin qui a validé

    @Column(name = "admin_notes", columnDefinition = "TEXT")
    private String adminNotes; // Notes de l'admin sur la candidature

    public Application() {
        this.applicationDate = LocalDateTime.now();
        this.status = "EN_ATTENTE";
        this.adminValidated = false; // Par défaut non validé
    }

    public Application(Candidate candidate, JobOffer jobOffer, String coverLetter) {
        this();
        this.candidate = candidate;
        this.jobOffer = jobOffer;
        this.coverLetter = coverLetter;
    }

    // Getters et Setters existants
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Candidate getCandidate() { return candidate; }
    public void setCandidate(Candidate candidate) { this.candidate = candidate; }

    public JobOffer getJobOffer() { return jobOffer; }
    public void setJobOffer(JobOffer jobOffer) { this.jobOffer = jobOffer; }

    public LocalDateTime getApplicationDate() { return applicationDate; }
    public void setApplicationDate(LocalDateTime applicationDate) { this.applicationDate = applicationDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getCoverLetter() { return coverLetter; }
    public void setCoverLetter(String coverLetter) { this.coverLetter = coverLetter; }

    // ✅ NOUVEAUX GETTERS/SETTERS
    public boolean isAdminValidated() { return adminValidated; }
    public void setAdminValidated(boolean adminValidated) { this.adminValidated = adminValidated; }

    public LocalDateTime getValidatedAt() { return validatedAt; }
    public void setValidatedAt(LocalDateTime validatedAt) { this.validatedAt = validatedAt; }

    public Long getValidatedBy() { return validatedBy; }
    public void setValidatedBy(Long validatedBy) { this.validatedBy = validatedBy; }

    public String getAdminNotes() { return adminNotes; }
    public void setAdminNotes(String adminNotes) { this.adminNotes = adminNotes; }
}