package com.baasconnect.model;

public class Admin extends User {

    public Admin() {
        super();
        setRole("ADMIN");
    }

    public Admin(int id, String name, String email, String password, String phone) {
        super(id, name, email, password, phone, "ADMIN");
    }

    public void verifyProvider(ServiceProvider provider) {
        if (provider != null) {
            provider.setCertificationStatus("VERIFIED");
        }
    }
}
