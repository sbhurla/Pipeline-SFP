public with sharing class OpportunityDiscountService {

    // Method 1: pure calculation with several branches
    public static Decimal calculateDiscount(Decimal amount, String tier) {
        if (amount == null || amount <= 0) {
            return 0;
        }
        Decimal rate = 0;
        if (tier == 'Gold') {
            rate = 0.20;
        } else if (tier == 'Silver') {
            rate = 0.10;
        } else if (tier == 'Bronze') {
            rate = 0.05;
        }
        return amount * rate;
    }

    // Method 2: SOQL and DML logic
    public static void applyDiscountToOpportunities(Set<Id> oppIds, String tier) {
        List<Opportunity> opps = [
            SELECT Id, Amount
            FROM Opportunity
            WHERE Id IN :oppIds
        ];
        List<Opportunity> toUpdate = new List<Opportunity>();

        for (Opportunity opp : opps) {
            Decimal discount = calculateDiscount(opp.Amount, tier);
            if (discount > 0) {
                opp.Description = 'Discount applied: ' + discount;
                toUpdate.add(opp);
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    // Method 3: tier lookup with multiple branches
    public static String getTierLabel(Decimal amount) {
        if (amount >= 100000) {
            return 'Gold';
        } else if (amount >= 50000) {
            return 'Silver';
        } else if (amount >= 10000) {
            return 'Bronze';
        }
        return 'None';
    }
}