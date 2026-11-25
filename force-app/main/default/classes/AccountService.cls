public with sharing class AccountService {

    /**
     * Returns accounts for a given industry.
     * Runs in user mode, so CRUD and FLS are enforced.
     */
    public static List<Account> getAccountsByIndustry(String industry) {
        if (String.isBlank(industry)) {
            return new List<Account>();
        }
        return [
            SELECT Id, Name, Industry
            FROM Account
            WHERE Industry = :industry
            WITH USER_MODE
            LIMIT 200
        ];
    }
}