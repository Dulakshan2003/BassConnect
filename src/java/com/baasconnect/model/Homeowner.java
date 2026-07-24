package com.baasconnect.model;

public class Homeowner extends User {

    public Homeowner() {
        super();
        setRole("CUSTOMER");
    }

    public Homeowner(int id, String name, String email, String password, String phone) {
        super(id, name, email, password, phone, "CUSTOMER");
    }
}
