package DatabaseManager;

import java.time.LocalDate;

public class ExpiredPolicyData {
   

    public ExpiredPolicyData(String customerId, String customerName, String mobileNumber, int policyId,
			String policyName, LocalDate expiryDate) {
		super();
		this.customerId = customerId;
		this.customerName = customerName;
		this.mobileNumber = mobileNumber;
		this.policyId = policyId;
		this.policyName = policyName;
		this.expiryDate = expiryDate;
	}
    
	public ExpiredPolicyData() {
		// TODO Auto-generated constructor stub
	}

	@Override
	public String toString() {
		return "ExpiredPolicyData [customerId=" + customerId + ", customerName=" + customerName + ", mobileNumber="
				+ mobileNumber + ", policyId=" + policyId + ", policyName=" + policyName + ", expiryDate=" + expiryDate
				+ "]";
	}
	
	private String customerId;
	private String customerName;
    private String mobileNumber;
    private int policyId;
    private String policyName;
    private LocalDate expiryDate;
    
	public String getCustomerId() {
		return customerId;
	}
	public void setCustomerId(String customerId) {
		this.customerId = customerId;
	}
	public String getCustomerName() {
		return customerName;
	}
	public void setCustomerName(String customerName) {
		this.customerName = customerName;
	}
	public String getMobileNumber() {
		return mobileNumber;
	}
	public void setMobileNumber(String mobileNumber) {
		this.mobileNumber = mobileNumber;
	}
	public int getPolicyId() {
		return policyId;
	}
	public void setPolicyId(int policyId) {
		this.policyId = policyId;
	}
	public String getPolicyName() {
		return policyName;
	}
	public void setPolicyName(String policyName) {
		this.policyName = policyName;
	}
	public LocalDate getExpiryDate() {
		return expiryDate;
	}
	public void setExpiryDate(LocalDate expiryDate) {
		this.expiryDate = expiryDate;
	}

    // constructor, getters, and setters
}

