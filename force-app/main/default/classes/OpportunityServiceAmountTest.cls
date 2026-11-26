@IsTest
private class OpportunityServiceAmountTest {

    @TestSetup
    static void setupData() {
        Date closeDate = Date.today().addDays(30);
        List<Opportunity> opps = new List<Opportunity>{
            new Opportunity(Name = 'Small Deal', StageName = 'Prospecting', CloseDate = closeDate, Amount = 1000),
            new Opportunity(Name = 'Medium Deal', StageName = 'Prospecting', CloseDate = closeDate, Amount = 5000),
            new Opportunity(Name = 'Large Deal', StageName = 'Qualification', CloseDate = closeDate, Amount = 10000)
        };
        insert opps;
    }

    @IsTest
    static void returnsOpportunitiesAtOrAboveMinimum() {
        Test.startTest();
        List<Opportunity> result = OpportunityService.getOpportunitiesByMinAmount(5000);
        Test.stopTest();

        Assert.areEqual(2, result.size(), 'Expected two opportunities at or above 5000');
        Assert.areEqual('Large Deal', result[0].Name, 'Highest amount should come first');
        Assert.areEqual('Medium Deal', result[1].Name, 'Second highest should follow');
    }

    @IsTest
    static void zeroMinimumReturnsAll() {
        Test.startTest();
        List<Opportunity> result = OpportunityService.getOpportunitiesByMinAmount(0);
        Test.stopTest();

        Assert.areEqual(3, result.size(), 'Zero minimum should return all opportunities');
    }

    @IsTest
    static void returnsEmptyListWhenNoMatch() {
        Test.startTest();
        List<Opportunity> result = OpportunityService.getOpportunitiesByMinAmount(999999);
        Test.stopTest();

        Assert.isTrue(result.isEmpty(), 'No opportunities should be above 999999');
    }

    @IsTest
    static void returnsEmptyListWhenNullOrNegative() {
        Test.startTest();
        List<Opportunity> nullResult = OpportunityService.getOpportunitiesByMinAmount(null);
        List<Opportunity> negativeResult = OpportunityService.getOpportunitiesByMinAmount(-1);
        Test.stopTest();

        Assert.isTrue(nullResult.isEmpty(), 'Null input should return empty list');
        Assert.isTrue(negativeResult.isEmpty(), 'Negative input should return empty list');
    }
}