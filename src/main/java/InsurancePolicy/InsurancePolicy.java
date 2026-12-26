package InsurancePolicy;

import Annotations.ClassMetadata;
import Annotations.Column;
import Annotations.ReflectiveClass;

@ClassMetadata(tableName = "policies")
public class InsurancePolicy implements ReflectiveClass {
  @Override
	public String toString() {
		return "InsurancePolicy [policyId=" + policyId + ", policyName=" + policyName + ", premiumAmount="
				+ premiumAmount + ", coverageDetails=" + coverageDetails + "]";
	}

  @Column(name = "policy_id", type = "INT", isPrimaryKey = true, autoIncrement = true)
  private int policyId;
  
  @Column(name = "policy_name", type = "VARCHAR(100)")
  private String policyName;
  
  @Column(name = "premium_amount", type = "DOUBLE")
  private double premiumAmount;
  
  @Column(name = "coverage_details", type = "TEXT")
  private String coverageDetails;
  
  public int getPolicyId() {
    return this.policyId;
  }
  
  public void setPolicyId(int policyId) {
    this.policyId = policyId;
  }
  
  public String getPolicyName() {
    return this.policyName;
  }
  
  public void setPolicyName(String policyName) {
    this.policyName = policyName;
  }
  
  public double getPremiumAmount() {
    return this.premiumAmount;
  }
  
  public void setPremiumAmount(double premiumAmount) {
    this.premiumAmount = premiumAmount;
  }
  
  public String getCoverageDetails() {
    return this.coverageDetails;
  }
  
  public void setCoverageDetails(String coverageDetails) {
    this.coverageDetails = coverageDetails;
  }
  
  public InsurancePolicy(int policyID2, String policyName, double premiumAmount, String coverageDetails) {
    this.policyId = policyID2;
    this.policyName = policyName;
    this.premiumAmount = premiumAmount;
    this.coverageDetails = coverageDetails;
  }
  
  public InsurancePolicy(String policyName, double premiumAmount, String coverageDetails) {
    this.policyName = policyName;
    this.premiumAmount = premiumAmount;
    this.coverageDetails = coverageDetails;
  }

public InsurancePolicy() {
	// TODO Auto-generated constructor stub
}

public InsurancePolicy(int id) {
	// TODO Auto-generated constructor stub
}

}
