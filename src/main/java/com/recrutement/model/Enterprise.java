package com.recrutement.model;

import jakarta.persistence.*;
import java.io.Serializable;

@Entity
@DiscriminatorValue("ENTERPRISE")
public class Enterprise extends User implements Serializable {
    
    private static final long serialVersionUID = 1L;

    private String address;
    
    @Lob
    @Column(columnDefinition = "TEXT")
    private String description;

    public Enterprise() {
        super();
    }

    public Enterprise(String email, String password, String name, String phoneNumber, String address, String description) {
        super(email, password, name, phoneNumber, "ENTERPRISE");
        this.address = address;
        this.description = description;
    }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}