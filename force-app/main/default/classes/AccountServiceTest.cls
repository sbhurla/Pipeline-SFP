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

    // getAccountsByIndustry tests

    @IsTest
    static void returnsMatchingAccountsByIndustry() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByIndustry('Technology');
        Test.stopTest();

        System.assertEquals(2, result.size(), 'Expected two Technology accounts');
    }

    @IsTest
    static void returnsEmptyListForBlankIndustry() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByIndustry('');
        Test.stopTest();

        System.assert(result.isEmpty(), 'Blank industry should return no records');
    }

    @IsTest
    static void returnsEmptyListForUnknownIndustry() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByIndustry('Unknown');
        Test.stopTest();

        System.assert(result.isEmpty(), 'Unknown industry should return no records');
    }

    // getAccountsByNamePrefix tests

    @IsTest
    static void returnsAccountsMatchingNamePrefix() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Acme');
        Test.stopTest();

        System.assertEquals(2, result.size(), 'Expected two accounts starting with Acme');
        System.assertEquals('Acme', result[0].Name, 'Results should be ordered by name');
        System.assertEquals('Acme Labs', result[1].Name);
    }

    @IsTest
    static void namePrefixSearchIgnoresCaseAndSpaces() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('  glob ');
        Test.stopTest();

        System.assertEquals(1, result.size(), 'Expected one account starting with glob');
        System.assertEquals('Globex', result[0].Name);
    }

    @IsTest
    static void returnsEmptyListForBlankNamePrefix() {
        Test.startTest();
        List<Account> nullResult = AccountService.getAccountsByNamePrefix(null);
        List<Account> blankResult = AccountService.getAccountsByNamePrefix('   ');
        Test.stopTest();

        System.assert(nullResult.isEmpty(), 'Null prefix should return no records');
        System.assert(blankResult.isEmpty(), 'Blank prefix should return no records');
    }

    @IsTest
    static void returnsEmptyListWhenNoNameMatches() {
        Test.startTest();
        List<Account> result = AccountService.getAccountsByNamePrefix('Zzz');
        Test.stopTest();

        System.assert(result.isEmpty(), 'No account should match the prefix Zzz');
    }
}