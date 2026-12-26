package Customer;

import java.time.LocalDate;

public class PurchasedPolicy {
    private int policyId;
    private String policyName;
    private double price;
    private LocalDate purchaseDate;

    public PurchasedPolicy(int policyId, String policyName, double price, LocalDate purchaseDate) {
        this.policyId = policyId;
        this.policyName = policyName;
        this.price = price;
        this.purchaseDate = purchaseDate;
    }

    // Getters
    public int getPolicyId() { return policyId; }
    public String getPolicyName() { return policyName; }
    public double getPrice() { return price; }
    public LocalDate getPurchaseDate() { return purchaseDate; }
}
