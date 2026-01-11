package com.recrutement.model;

import jakarta.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "interviews")
public class Interview implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "application_id", nullable = false)
    private Application application;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "interview_slot_id", nullable = false)
    private InterviewSlot interviewSlot;

    @Column(name = "channel_name", nullable = false)
    private String channelName;

    @Column(name = "status")
    private String status; // SCHEDULED, COMPLETED, CANCELLED

    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes; // Notes de l'admin ou de l'entreprise

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "scheduled_by")
    private Long scheduledBy; // ID de l'admin qui a planifié

    public Interview() {
        this.createdAt = LocalDateTime.now();
        this.status = "SCHEDULED";
    }

    public Interview(Application application, InterviewSlot slot, String channelName) {
        this();
        this.application = application;
        this.interviewSlot = slot;
        this.channelName = channelName;
    }

    // Getters et Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Application getApplication() {
        return application;
    }

    public void setApplication(Application application) {
        this.application = application;
    }

    public InterviewSlot getInterviewSlot() {
        return interviewSlot;
    }

    public void setInterviewSlot(InterviewSlot slot) {
        this.interviewSlot = slot;
    }

    public String getChannelName() {
        return channelName;
    }

    public void setChannelName(String channelName) {
        this.channelName = channelName;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public Long getScheduledBy() {
        return scheduledBy;
    }

    public void setScheduledBy(Long scheduledBy) {
        this.scheduledBy = scheduledBy;
    }
}