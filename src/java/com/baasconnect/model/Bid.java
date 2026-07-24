package com.baasconnect.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Bid {
    private int id;
    private int taskId;
    private int providerId;
    private String providerName; // Helper for display
    private double providerRating; // Helper for sorting/display
    private double price;
    private Date availabilityDate;
    private int durationHours;
    private String proposalText;
    private BidStatus status; // PENDING, ACCEPTED, REJECTED
    private Timestamp createdAt;

    public Bid() {
        this.status = BidStatus.PENDING;
    }

    public Bid(int id, int taskId, int providerId, double price, Date availabilityDate, 
               int durationHours, String proposalText, BidStatus status, Timestamp createdAt) {
        this.id = id;
        this.taskId = taskId;
        this.providerId = providerId;
        this.price = price;
        this.availabilityDate = availabilityDate;
        this.durationHours = durationHours;
        this.proposalText = proposalText;
        this.status = status;
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getTaskId() {
        return taskId;
    }

    public void setTaskId(int taskId) {
        this.taskId = taskId;
    }

    public int getProviderId() {
        return providerId;
    }

    public void setProviderId(int providerId) {
        this.providerId = providerId;
    }

    public String getProviderName() {
        return providerName;
    }

    public void setProviderName(String providerName) {
        this.providerName = providerName;
    }

    public double getProviderRating() {
        return providerRating;
    }

    public void setProviderRating(double providerRating) {
        this.providerRating = providerRating;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public Date getAvailabilityDate() {
        return availabilityDate;
    }

    public void setAvailabilityDate(Date availabilityDate) {
        this.availabilityDate = availabilityDate;
    }

    public int getDurationHours() {
        return durationHours;
    }

    public void setDurationHours(int durationHours) {
        this.durationHours = durationHours;
    }

    public String getProposalText() {
        return proposalText;
    }

    public void setProposalText(String proposalText) {
        this.proposalText = proposalText;
    }

    public BidStatus getStatus() {
        return status;
    }

    public void setStatus(BidStatus status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
