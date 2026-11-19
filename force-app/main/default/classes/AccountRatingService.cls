/**
 * @description Service class that calculates and updates the Rating of Account
 *              records based on their Annual Revenue.
 *
 *              Design notes:
 *              - Runs with sharing and enforces CRUD/FLS through USER_MODE.
 *              - Fully bulkified: one SOQL query and one DML statement per call.
 *              - Returns a per-record result so callers can handle partial failures.
 */
public with sharing class AccountRatingService {

    /** @description Custom exception for validation and DML failures. */
    public class AccountRatingException extends Exception {}

    /** @description Result wrapper returned for each updated Account. */
    public class RatingResult {
        @AuraEnabled public Id accountId;
        @AuraEnabled public String rating;
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String message;

        public RatingResult(Id accountId, String rating, Boolean isSuccess, String message) {
            this.accountId = accountId;
            this.rating = rating;
            this.isSuccess = isSuccess;
            this.message = message;
        }
    }

    @TestVisible private static final Decimal HOT_THRESHOLD = 1000000;
    @TestVisible private static final Decimal WARM_THRESHOLD = 100000;

    @TestVisible private static final String RATING_HOT = 'Hot';
    @TestVisible private static final String RATING_WARM = 'Warm';
    @TestVisible private static final String RATING_COLD = 'Cold';

    /**
     * @description Calculates the rating for a given annual revenue.
     * @param annualRevenue The Account annual revenue. Null is treated as Cold.
     * @return The calculated rating value.
     */
    public static String calculateRating(Decimal annualRevenue) {
        if (annualRevenue == null) {
            return RATING_COLD;
        }
        if (annualRevenue >= HOT_THRESHOLD) {
            return RATING_HOT;
        }
        if (annualRevenue >= WARM_THRESHOLD) {
            return RATING_WARM;
        }
        return RATING_COLD;
    }

    /**
     * @description Recalculates and updates the rating for the given Accounts.
     *              Only records whose rating actually changes are updated.
     * @param accountIds The Ids of the Accounts to process.
     * @return A list of results, one per Account that needed an update.
     * @throws AccountRatingException when no Ids are supplied or the DML is not permitted.
     */
    public static List<RatingResult> updateRatings(Set<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            throw new AccountRatingException('At least one Account Id is required.');
        }

        List<Account> accounts = [
            SELECT Id, AnnualRevenue, Rating
            FROM Account
            WHERE Id IN :accountIds
            WITH USER_MODE
        ];

        List<Account> accountsToUpdate = new List<Account>();
        for (Account acc : accounts) {
            String newRating = calculateRating(acc.AnnualRevenue);
            if (acc.Rating != newRating) {
                accountsToUpdate.add(new Account(Id = acc.Id, Rating = newRating));
            }
        }

        List<RatingResult> results = new List<RatingResult>();
        if (accountsToUpdate.isEmpty()) {
            return results;
        }

        List<Database.SaveResult> saveResults;
        try {
            saveResults = Database.update(accountsToUpdate, false, AccessLevel.USER_MODE);
        } catch (DmlException e) {
            throw new AccountRatingException('Unable to update Account ratings: ' + e.getMessage());
        }

        for (Integer i = 0; i < saveResults.size(); i++) {
            Database.SaveResult saveResult = saveResults[i];
            Account acc = accountsToUpdate[i];
            if (saveResult.isSuccess()) {
                results.add(new RatingResult(acc.Id, acc.Rating, true, 'Rating updated.'));
            } else {
                results.add(new RatingResult(
                    acc.Id,
                    acc.Rating,
                    false,
                    saveResult.getErrors()[0].getMessage()
                ));
            }
        }
        return results;
    }
}