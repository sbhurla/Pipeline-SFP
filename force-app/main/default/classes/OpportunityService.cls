public with sharing class OpportunityService {

    /**
     * Returns opportunities with an amount greater than or equal to the minimum.
     * Results are ordered by amount, highest first.
     * Runs in user mode, so CRUD and FLS are enforced.
     */
    public static List<Opportunity> getOpportunitiesByMinAmount(Decimal minAmount) {
        if (minAmount == null || minAmount < 0) {
            return new List<Opportunity>();
        }
        return [
            SELECT Id, Name, StageName, Amount
            FROM Opportunity
            WHERE Amount >= :minAmount
            WITH USER_MODE
            ORDER BY Amount DESC
            LIMIT 200
        ];
    }
}