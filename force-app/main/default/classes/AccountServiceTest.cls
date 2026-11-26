@IsTest
private class AccountServiceTest {

    @TestSetup
    static void setup() {
        insert new List<Account>{
            new Account(Name = 'Acme', Industry = 'Technology'),
            new Account(Name = 'Acme Labs', Industry = 'Technology'),
            new Account(Name = 'Globex', Industry = 'Energy')
        };
    }

    // Covers the query path: a valid prefix runs the SOQL and returns ordered results.
    @IsTest
    static void returnsAccountsMatchingNamePrefix() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Acme');
        Test.stopTest();

        System.assertEquals(2, result.size(), 'Expected two accounts starting with Acme');
        System.assertEquals('Acme', result[0].Name, 'Results should be ordered by name');
        System.assertEquals('Acme Labs', result[1].Name, 'Second result should be Acme Labs');
    }

    // Covers trim() and the case insensitive LIKE.
    @IsTest
    static void searchIgnoresCaseAndSurroundingSpaces() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('  glob ');
        Test.stopTest();

        System.assertEquals(1, result.size(), 'Expected one account starting with glob');
        System.assertEquals('Globex', result[0].Name, 'Expected Globex to be returned');
    }

    // Covers the String.isBlank() true branch for null.
    @IsTest
    static void returnsEmptyListForNullPrefix() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix(null);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should never be null');
        System.assert(result.isEmpty(), 'Null prefix should return no records');
    }

    // Covers the String.isBlank() true branch for empty and whitespace only values.
    @IsTest
    static void returnsEmptyListForEmptyAndWhitespacePrefix() {
        Test.startTest();
        List<Account> emptyResult = AccountService.getAccountsByNamePrefix('');
        List<Account> blankResult = AccountService.getAccountsByNamePrefix('   ');
        Test.stopTest();

        System.assert(emptyResult.isEmpty(), 'Empty prefix should return no records');
        System.assert(blankResult.isEmpty(), 'Whitespace only prefix should return no records');
    }

    // Covers a valid prefix that matches nothing.
    @IsTest
    static void returnsEmptyListWhenNoNameMatches() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Zzz');
        Test.stopTest();

        System.assert(result.isEmpty(), 'No account should match the prefix Zzz');
    }

    // Confirms this is a starts-with search, not a contains search.
    @IsTest
    static void doesNotMatchWhenPrefixIsInTheMiddle() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Labs');
        Test.stopTest();

        System.assert(result.isEmpty(), 'Prefix search should not match text in the middle of a name');
    }

    // Confirms the LIMIT 200 cap with bulk data.
    @IsTest
    static void returnsAtMostTwoHundredRecords() {
        List<Account> bulkAccounts = new List<Account>();
        for (Integer i = 0; i < 205; i++) {
            bulkAccounts.add(new Account(Name = 'Bulk Account ' + i));
        }
        insert bulkAccounts;

        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Bulk Account');
        Test.stopTest();

        System.assertEquals(200, result.size(), 'Result should be capped at 200 records');
    }
}