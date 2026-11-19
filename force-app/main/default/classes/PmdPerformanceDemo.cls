public with sharing class PmdPerformanceDemo {

    public static void updateAccountContacts(List<Account> accounts) {
        for (Account acc : accounts) {
            // Violation 1: SOQL inside a loop
            List<Contact> contacts = [
                SELECT Id, LastName
                FROM Contact
                WHERE AccountId = :acc.Id
            ];

            for (Contact c : contacts) {
                c.Description = 'Reviewed';
                // Violation 2: DML inside a loop
                update c;
            }
        }
    }
}