package com.baasconnect.model;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class ServiceProvider extends User {
    private String skills; // Comma-separated (e.g. "Plumber,Electrician")
    private double rating;
    private String certificationStatus; // "UNVERIFIED", "VERIFIED"
    private String availability; // "AVAILABLE", "BUSY"
    private int experienceYears;

    public ServiceProvider() {
        super();
        setRole("PROVIDER");
        this.certificationStatus = "UNVERIFIED";
        this.availability = "AVAILABLE";
        this.rating = 0.0;
        this.experienceYears = 0;
    }

    public ServiceProvider(int id, String name, String email, String password, String phone, 
                           String skills, double rating, String certificationStatus, 
                           String availability, int experienceYears) {
        super(id, name, email, password, phone, "PROVIDER");
        this.skills = skills;
        this.rating = rating;
        this.certificationStatus = certificationStatus;
        this.availability = availability;
        this.experienceYears = experienceYears;
    }

    public List<String> getSkillsList() {
        if (skills == null || skills.trim().isEmpty()) {
            return new ArrayList<>();
        }
        return Arrays.asList(skills.split("\\s*,\\s*"));
    }

    public void setSkillsList(List<String> skillsList) {
        if (skillsList == null || skillsList.isEmpty()) {
            this.skills = "";
        } else {
            this.skills = String.join(",", skillsList);
        }
    }

    public String getSkills() {
        return skills;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public double getRating() {
        return rating;
    }

    public void setRating(double rating) {
        this.rating = rating;
    }

    public String getCertificationStatus() {
        return certificationStatus;
    }

    public void setCertificationStatus(String certificationStatus) {
        this.certificationStatus = certificationStatus;
    }

    public String getAvailability() {
        return availability;
    }

    public void setAvailability(String availability) {
        this.availability = availability;
    }

    public int getExperienceYears() {
        return experienceYears;
    }

    public void setExperienceYears(int experienceYears) {
        this.experienceYears = experienceYears;
    }
}
