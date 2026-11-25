public with sharing class AccountService {

             * Returns accounts whose name starts with the given prefix.
             * The search is case insensitive in SOQL. Runs in user mode,
             * so CRUD and FLS are enforced.
             */
             public static List<Account> getAccountsByNamePrefix(String prefix) {
             if (String.isBlank(prefix)) {
             return new List<Account>();
             }
             String searchTerm = prefix.trim() + '%';
             return [
             SELECT Id, Name, Industry
             FROM Account
             WHERE Name LIKE :searchTerm
             WITH USER_MODE
             ORDER BY Name
             LIMIT 200
             ];
             }
}