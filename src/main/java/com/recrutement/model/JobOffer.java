package com.recrutement.model;

import jakarta.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "job_offers")
public class JobOffer implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    @Lob
    @Column(columnDefinition = "TEXT")
    private String description;

    private String contractType;

    private String location;

    @Column(name = "published_date")
    private LocalDateTime publishedDate;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "enterprise_id", nullable = false)
    private Enterprise enterprise;

    @OneToMany(
        mappedBy = "jobOffer",
        cascade = CascadeType.ALL,
        orphanRemoval = true,
        fetch = FetchType.LAZY
    )
    private List<Application> applications = new ArrayList<>();

    /* =====================================================
       🔥 ADDITION (NOT PERSISTED – SAFE FOR JSP)
       ===================================================== */
    @Transient
    private int applicationCount;

    // =====================================================
    // Constructors
    // =====================================================
    public JobOffer() {
        this.publishedDate = LocalDateTime.now();
    }

    public JobOffer(String title, String description,
                    String contractType, String location,
                    Enterprise enterprise) {
        this.title = title;
        this.description = description;
        this.contractType = contractType;
        this.location = location;
        this.enterprise = enterprise;
        this.publishedDate = LocalDateTime.now();
    }

    // =====================================================
    // Getters & Setters
    // =====================================================
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getContractType() { return contractType; }
    public void setContractType(String contractType) { this.contractType = contractType; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public LocalDateTime getPublishedDate() { return publishedDate; }
    public void setPublishedDate(LocalDateTime publishedDate) { this.publishedDate = publishedDate; }

    public Enterprise getEnterprise() { return enterprise; }
    public void setEnterprise(Enterprise enterprise) { this.enterprise = enterprise; }

    public List<Application> getApplications() { return applications; }
    public void setApplications(List<Application> applications) { this.applications = applications; }

    /* =====================================================
       ✅ Transient field accessors
       ===================================================== */
    public int getApplicationCount() {
        return applicationCount;
    }

    public void setApplicationCount(int applicationCount) {
        this.applicationCount = applicationCount;
    }
}
