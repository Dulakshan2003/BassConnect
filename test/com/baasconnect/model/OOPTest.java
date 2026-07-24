package com.baasconnect.model;

public class OOPTest {

    public static void main(String[] args) {
        System.out.println("==================================================");
        System.out.println("         BAAS CONNECT OOP VALIDATION TEST         ");
        System.out.println("==================================================");

        try {
            testInheritanceAndPolymorphism();
            testEncapsulation();
            testTaskStatusTransitions();
            testAdminVerificationBehavior();
            
            System.out.println("\nSUCCESS: All OOP model validation tests passed!");
        } catch (AssertionError e) {
            System.err.println("\nFAILURE: An assertion failed during testing: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("\nERROR: Unexpected error occurred during testing: " + e.getMessage());
            e.printStackTrace();
        }
        System.out.println("==================================================");
    }

    /**
     * Asserts that Homeowner and ServiceProvider correctly inherit from User and display polymorphic behavior.
     */
    private static void testInheritanceAndPolymorphism() {
        System.out.println("Testing Inheritance & Polymorphism...");
        
        // Polymorphic instantiation (assigning subclasses to abstract User references)
        User client = new Homeowner(1, "Alice Smith", "alice@example.com", "pass123", "0771112223");
        User worker = new ServiceProvider(2, "Bob Miller", "bob@example.com", "pass456", "0773334445", 
                "Plumber,Electrician", 0.0, "UNVERIFIED", "AVAILABLE", 5);
        
        // Verify types and fields
        assert client instanceof User : "Homeowner must inherit from User";
        assert worker instanceof User : "ServiceProvider must inherit from User";
        
        assert "CUSTOMER".equals(client.getRole()) : "Homeowner role must be CUSTOMER";
        assert "PROVIDER".equals(worker.getRole()) : "ServiceProvider role must be PROVIDER";
        
        System.out.println(" - [OK] Inheritance and roles validated.");
    }

    /**
     * Asserts that attributes are correctly encapsulated and modifiable via getter/setter methods.
     */
    private static void testEncapsulation() {
        System.out.println("Testing Encapsulation...");
        
        ServiceProvider worker = new ServiceProvider();
        worker.setName("Charlie");
        worker.setExperienceYears(10);
        worker.setSkills("Carpenter");
        
        assert "Charlie".equals(worker.getName()) : "Name was not encapsulated correctly";
        assert worker.getExperienceYears() == 10 : "Experience years were not encapsulated correctly";
        assert "Carpenter".equals(worker.getSkills()) : "Skills were not encapsulated correctly";
        
        // Validate skill list helper splitting
        assert worker.getSkillsList().contains("Carpenter") : "Skills splitting helper failed";
        
        System.out.println(" - [OK] Private properties and accessors validated.");
    }

    /**
     * Asserts that TaskStatus and BidStatus enums act as expected.
     */
    private static void testTaskStatusTransitions() {
        System.out.println("Testing Task and Bid Status States...");
        
        Task task = new Task();
        assert task.getStatus() == TaskStatus.PENDING : "Default task status should be PENDING";
        
        task.setStatus(TaskStatus.BIDDING_OPEN);
        assert task.getStatus() == TaskStatus.BIDDING_OPEN : "Failed to change task status to BIDDING_OPEN";
        
        task.setStatus(TaskStatus.ACCEPTED);
        assert task.getStatus() == TaskStatus.ACCEPTED : "Failed to change task status to ACCEPTED";
        
        task.setStatus(TaskStatus.COMPLETED);
        assert task.getStatus() == TaskStatus.COMPLETED : "Failed to change task status to COMPLETED";
        
        System.out.println(" - [OK] State enums and transitions validated.");
    }

    /**
     * Asserts that Admin can verify provider certifications.
     */
    private static void testAdminVerificationBehavior() {
        System.out.println("Testing Admin certification verification action...");
        
        Admin admin = new Admin(99, "Admin Chief", "admin@baasconnect.com", "sec123", "0770000000");
        ServiceProvider worker = new ServiceProvider(2, "Bob Miller", "bob@example.com", "pass456", "0773334445", 
                "Plumber", 0.0, "UNVERIFIED", "AVAILABLE", 5);
        
        assert "UNVERIFIED".equals(worker.getCertificationStatus()) : "Default provider state should be UNVERIFIED";
        
        admin.verifyProvider(worker);
        assert "VERIFIED".equals(worker.getCertificationStatus()) : "Admin verifyProvider action failed to update state";
        
        System.out.println(" - [OK] Administrative operations validated.");
    }
}
