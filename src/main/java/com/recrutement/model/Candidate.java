package com.recrutement.model;

import jakarta.persistence.*;
import java.io.Serializable;

@Entity
@DiscriminatorValue("CANDIDATE")
public class Candidate extends User implements Serializable {
    
    private static final long serialVersionUID = 1L;

    private String title;
    
    @Lob
    @Column(columnDefinition = "TEXT")
    private String skills;

    @Lob
    @Column(columnDefinition = "TEXT")
    private String cvUrl;
    @Lob
    @Column(columnDefinition = "TEXT")
    private String diplomas;
    public Candidate() {
        super();
    }

    public Candidate(String email, String password, String name, String phoneNumber, String title, String skills) {
        super(email, password, name, phoneNumber, "CANDIDATE");
        this.title = title;
        this.skills = skills;
    }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSkills() { return skills; }
    public void setSkills(String skills) { this.skills = skills; }

    public String getCvUrl() { return cvUrl; }
    public void setCvUrl(String cvUrl) { this.cvUrl = cvUrl; }
    
    public String getDiplomas() { return diplomas; }
    public void setDiplomas(String diplomas) { this.diplomas = diplomas; }
}