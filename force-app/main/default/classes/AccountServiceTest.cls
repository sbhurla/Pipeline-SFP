@IsTest
private class AccountServiceTest {

    @TestSetup
    static void setup() {
        insert new List<Account>{
            new Account(Name = 'Acme', Industry = 'Technology'),
            new Account(Name = 'Globex', Industry = 'Energy')
        };
    }

    @IsTest
    static void returnsMatchingAccounts() {
        List<Account> result = AccountService.getAccountsByIndustry('Technology');
        System.assertEquals(1, result.size(), 'Expected one Technology account');
        System.assertEquals('Acme', result[0].Name);
    }

    @IsTest
    static void returnsEmptyListForBlankIndustry() {
        List<Account> result = AccountService.getAccountsByIndustry('');
        System.assert(result.isEmpty(), 'Blank industry should return no records');
    }
}