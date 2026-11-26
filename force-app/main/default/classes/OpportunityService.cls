public with sharing class OpportunityService {

    /**
     * Returns opportunities for a given stage name.
     * Runs in user mode, so CRUD and FLS are enforced.
     */
    public static List<Opportunity> getOpportunitiesByStage(String stageName) {
        if (String.isBlank(stageName)) {
            return new List<Opportunity>();
        }
        return [
            SELECT Id, Name, StageName, Amount
            FROM Opportunity
            WHERE StageName = :stageName
            WITH USER_MODE
            LIMIT 200
        ];
    }
}