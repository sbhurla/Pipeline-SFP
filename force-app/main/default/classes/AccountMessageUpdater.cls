/**
 * @description This class is used to update the Message__c field on Account records.
 * It provides a utility method to perform this update in bulk.
 */
public with sharing class AccountMessageUpdater {

    /**
     * @description Updates the Message__c field on a list of specified Account records.
     * @param accountIds A list of IDs for the Account records to be updated.
     * @param message The new text value to set for the Message__c field.
     */
     //Changes by Dev1
    public static void updateAccountMessages(List<Id> accountIds, String message) {
        // Check if the list of account IDs is empty or null to avoid an unnecessary query.
        if (accountIds == null || accountIds.isEmpty()) {
            System.debug('The list of account IDs is empty. No accounts will be updated.');
            return;
        }

        try {
            // Query for the accounts that match the provided IDs.
            //Test change for Dev1 New - Dec 6
            // Using a SOQL FOR loop is efficient for processing records.
            List<Account> accountsToUpdate = [SELECT Id, Message__c FROM Account WHERE Id IN :accountIds];

            // If no accounts are found, there's nothing to update. Edit by Dev 1
            if (accountsToUpdate.isEmpty()) {
                System.debug('No matching accounts were found for the provided IDs.');
                return;
            }
           
 // If no accounts are found, there's nothing to update. Edit by Dev 1
            
            for (Account acc : accountsToUpdate) {
                acc.Message__c = message;
            }
             //change for Bluestar
           // Iterate over the queried accounts and update the Message__c field. Edit by Dev 2
            // Perform the DML operation to save the changes to the database. Edit by dev 3
            // This is done outside the loop to respect governor limits (bulkification).
            update accountsToUpdate;
            //Changes by Dev2
        //Changes for Essential Demo

        } catch (DmlException e) {
            // Handle any DML exceptions, such as validation rule failures or trigger errors.
            //Change 2 for TAM
            System.debug('An error occurred during the DML operation: ' + e.getMessage());
            // Depending on requirements, you might re-throw the exception or handle it differently.
            // throw e;
        } catch (QueryException e) {
            // Handle any query exceptions.
            System.debug('An error occurred during the SOQL query: ' + e.getMessage());
        }
    }
}