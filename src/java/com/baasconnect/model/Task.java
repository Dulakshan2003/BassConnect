package com.baasconnect.model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class Task {
    private int id;
    private int homeownerId;
    private String homeownerName; // Helper to display homeowner name easily
    private String title;
    private String description;
    private String category; // 'Plumber', 'Electrician', 'Carpenter'
    private double budget;
    private TaskStatus status; // PENDING, BIDDING_OPEN, ACCEPTED, COMPLETED, CANCELLED
    private Timestamp createdAt;
    private Integer selectedBidId;
    private List<Bid> bids = new ArrayList<>();

    public Task() {
        this.status = TaskStatus.PENDING;
    }

    public Task(int id, int homeownerId, String title, String description, String category, 
                double budget, TaskStatus status, Timestamp createdAt, Integer selectedBidId) {
        this.id = id;
        this.homeownerId = homeownerId;
        this.title = title;
        this.description = description;
        this.category = category;
        this.budget = budget;
        this.status = status;
        this.createdAt = createdAt;
        this.selectedBidId = selectedBidId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getHomeownerId() {
        return homeownerId;
    }

    public void setHomeownerId(int homeownerId) {
        this.homeownerId = homeownerId;
    }

    public String getHomeownerName() {
        return homeownerName;
    }

    public void setHomeownerName(String homeownerName) {
        this.homeownerName = homeownerName;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public double getBudget() {
        return budget;
    }

    public void setBudget(double budget) {
        this.budget = budget;
    }

    public TaskStatus getStatus() {
        return status;
    }

    public void setStatus(TaskStatus status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Integer getSelectedBidId() {
        return selectedBidId;
    }

    public void setSelectedBidId(Integer selectedBidId) {
        this.selectedBidId = selectedBidId;
    }

    public List<Bid> getBids() {
        return bids;
    }

    public void setBids(List<Bid> bids) {
        this.bids = bids;
    }
}
