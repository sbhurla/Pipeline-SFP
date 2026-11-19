/**
 * @description This class contains the unit tests for the AccountMessageUpdater class.
 * It ensures that the class logic is correct and maintains high code coverage.
 */
@isTest
private class AccountMessageUpdaterTest {

    /**
     * @description Creates a common set of test data (one Account) to be used by all test methods in this class.This is a new comment
     */
    @TestSetup
    static void makeData(){
        Account testAccount = new Account(Name='Test Account for Message', Message__c='Initial Message');
        insert testAccount;
    }

    /**
     * @description Tests the successful update of the Message__c field on a single account.And this as well
     */
    @isTest
    static void testUpdateSingleAccountMessage() {
        // Arrange: Retrieve the test account created in the setup method.
        Account acc = [SELECT Id, Message__c FROM Account WHERE Name = 'Test Account for Message' LIMIT 1];
        String newMessage = 'This is the new updated message.';

        // Act: Call the method to be tested.
        Test.startTest();
        AccountMessageUpdater.updateAccountMessages(new List<Id>{acc.Id}, newMessage);
        Test.stopTest();

        // Assert: Verify that the message was updated correctly.
        Account updatedAccount = [SELECT Message__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(newMessage, updatedAccount.Message__c, 'The account message should have been updated.');
    }

    /**
     * @description Tests the bulk update functionality with multiple accounts.
     */
    @isTest
    static void testBulkUpdateAccountMessages() {
        // Arrange: Create a list of 200 accounts for bulk testing.
        List<Account> bulkAccounts = new List<Account>();
        for(Integer i = 0; i < 200; i++) {
            bulkAccounts.add(new Account(Name='Bulk Account ' + i, Message__c='Original Bulk Message'));
        }
        insert bulkAccounts;

        List<Id> accountIds = new List<Id>();
        for(Account acc : bulkAccounts) {
            accountIds.add(acc.Id);
        }
        String bulkMessage = 'Updated message for all bulk accounts.';

        // Act: Call the method with the list of new account IDs.
        Test.startTest();
        AccountMessageUpdater.updateAccountMessages(accountIds, bulkMessage);
        Test.stopTest();

        // Assert: Verify that at least the first and last accounts in the list were updated.
        Account firstAccount = [SELECT Message__c FROM Account WHERE Id = :accountIds[0]];
        Account lastAccount = [SELECT Message__c FROM Account WHERE Id = :accountIds[199]];

        System.assertEquals(bulkMessage, firstAccount.Message__c, 'The first bulk account should be updated.');
        System.assertEquals(bulkMessage, lastAccount.Message__c, 'The last bulk account should be updated.');
    }

    /**
     * @description Tests that the method handles a null list of IDs gracefully.
     */
    @isTest
    static void testNullIdList() {
        // Act: Call the method with a null list.
        Test.startTest();
        // No exception should be thrown.
        AccountMessageUpdater.updateAccountMessages(null, 'Some Message');
        Test.stopTest();

        // Assert: No direct assertion is needed; the test passes if no error occurs.
        System.assert(true, 'The method should handle a null list without crashing.');
    }

    /**
     * @description Tests that the method handles an empty list of IDs gracefully.
     */
    @isTest
    static void testEmptyIdList() {
        // Act: Call the method with an empty list.
        Test.startTest();
        // No exception should be thrown.
        AccountMessageUpdater.updateAccountMessages(new List<Id>(), 'Some Message');
        Test.stopTest();

        // Assert: No direct assertion is needed; the test passes if no error occurs.
        System.assert(true, 'The method should handle an empty list without crashing.');
    }
}