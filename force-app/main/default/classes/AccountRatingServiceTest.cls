/**
 * @description Test class for AccountRatingService.
 *              Covers positive, negative, boundary, bulk (200 records) and
 *              restricted-user scenarios.
 */
@IsTest
private class AccountRatingServiceTest {

    private static final Integer BULK_SIZE = 200;

    @TestSetup
    static void setupData() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < BULK_SIZE; i++) {
            Decimal revenue;
            if (Math.mod(i, 3) == 0) {
                revenue = 2000000;   // Hot
            } else if (Math.mod(i, 3) == 1) {
                revenue = 500000;    // Warm
            } else {
                revenue = 1000;      // Cold
            }
            accounts.add(new Account(Name = 'Rating Test Account ' + i, AnnualRevenue = revenue));
        }
        insert accounts;
    }

    // ---------------------------------------------------------------
    // calculateRating
    // ---------------------------------------------------------------

    @IsTest
    static void calculateRating_nullRevenue_returnsCold() {
        System.assertEquals('Cold', AccountRatingService.calculateRating(null));
    }

    @IsTest
    static void calculateRating_boundaries_returnExpectedRatings() {
        System.assertEquals('Cold', AccountRatingService.calculateRating(0));
        System.assertEquals('Cold', AccountRatingService.calculateRating(99999));
        System.assertEquals('Warm', AccountRatingService.calculateRating(100000));
        System.assertEquals('Warm', AccountRatingService.calculateRating(999999));
        System.assertEquals('Hot', AccountRatingService.calculateRating(1000000));
        System.assertEquals('Hot', AccountRatingService.calculateRating(50000000));
    }

    // ---------------------------------------------------------------
    // updateRatings
    // ---------------------------------------------------------------

    @IsTest
    static void updateRatings_bulkAccounts_updatesAllRatings() {
        Map<Id, Account> accountsById = new Map<Id, Account>([SELECT Id FROM Account]);

        Test.startTest();
        List<AccountRatingService.RatingResult> results =
            AccountRatingService.updateRatings(accountsById.keySet());
        Test.stopTest();

        System.assertEquals(BULK_SIZE, results.size(), 'Every account should have been updated.');
        for (AccountRatingService.RatingResult result : results) {
            System.assert(result.isSuccess, 'Unexpected failure: ' + result.message);
        }

        System.assertEquals(67, [SELECT COUNT() FROM Account WHERE Rating = 'Hot']);
        System.assertEquals(67, [SELECT COUNT() FROM Account WHERE Rating = 'Warm']);
        System.assertEquals(66, [SELECT COUNT() FROM Account WHERE Rating = 'Cold']);
    }

    @IsTest
    static void updateRatings_nullRevenue_setsColdRating() {
        Account acc = new Account(Name = 'No Revenue Account', AnnualRevenue = null);
        insert acc;

        Test.startTest();
        List<AccountRatingService.RatingResult> results =
            AccountRatingService.updateRatings(new Set<Id>{ acc.Id });
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Cold', results[0].rating);
        System.assertEquals('Cold', [SELECT Rating FROM Account WHERE Id = :acc.Id].Rating);
    }

    @IsTest
    static void updateRatings_alreadyCorrect_returnsNoResults() {
        Map<Id, Account> accountsById = new Map<Id, Account>([SELECT Id FROM Account]);
        AccountRatingService.updateRatings(accountsById.keySet());

        Test.startTest();
        List<AccountRatingService.RatingResult> secondRun =
            AccountRatingService.updateRatings(accountsById.keySet());
        Test.stopTest();

        System.assert(secondRun.isEmpty(), 'No record should need a second update.');
    }

    @IsTest
    static void updateRatings_unknownIds_returnsNoResults() {
        Account acc = new Account(Name = 'To Be Deleted', AnnualRevenue = 5000000);
        insert acc;
        Id deletedId = acc.Id;
        delete acc;

        Test.startTest();
        List<AccountRatingService.RatingResult> results =
            AccountRatingService.updateRatings(new Set<Id>{ deletedId });
        Test.stopTest();

        System.assert(results.isEmpty());
    }

    @IsTest
    static void updateRatings_nullInput_throwsException() {
        Boolean exceptionThrown = false;
        try {
            AccountRatingService.updateRatings(null);
        } catch (AccountRatingService.AccountRatingException e) {
            exceptionThrown = true;
            System.assertEquals('At least one Account Id is required.', e.getMessage());
        }
        System.assert(exceptionThrown, 'An exception should have been thrown.');
    }

    @IsTest
    static void updateRatings_emptyInput_throwsException() {
        Boolean exceptionThrown = false;
        try {
            AccountRatingService.updateRatings(new Set<Id>());
        } catch (AccountRatingService.AccountRatingException e) {
            exceptionThrown = true;
        }
        System.assert(exceptionThrown, 'An exception should have been thrown.');
    }

    @IsTest
    static void updateRatings_readOnlyUser_doesNotUpdateRecords() {
        List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = 'Read Only' LIMIT 1];
        if (profiles.isEmpty()) {
            // The Read Only profile is not available in this org, so nothing to verify.
            return;
        }

        String uniqueKey = String.valueOf(System.currentTimeMillis());
        User readOnlyUser = new User(
            Alias = 'rdonly',
            Email = 'readonly.' + uniqueKey + '@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'ReadOnlyTester',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = profiles[0].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            Username = 'readonly.' + uniqueKey + '@example.com.test'
        );
        insert readOnlyUser;

        Map<Id, Account> accountsById = new Map<Id, Account>([SELECT Id FROM Account]);

        Test.startTest();
        System.runAs(readOnlyUser) {
            try {
                AccountRatingService.updateRatings(accountsById.keySet());
            } catch (Exception e) {
                // An access failure is the expected outcome for this user.
                System.debug('Expected access failure: ' + e.getMessage());
            }
        }
        Test.stopTest();

        System.assertEquals(
            0,
            [SELECT COUNT() FROM Account WHERE Rating != NULL],
            'A read only user must not be able to change ratings.'
        );
    }
}