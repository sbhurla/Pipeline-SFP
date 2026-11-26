@IsTest
private class OpportunityServiceStageTest {

    @TestSetup
    static void setupData() {
        Date closeDate = Date.today().addDays(30);
        List<Opportunity> opps = new List<Opportunity>{
            new Opportunity(Name = 'Opp One', StageName = 'Prospecting', CloseDate = closeDate, Amount = 1000),
            new Opportunity(Name = 'Opp Two', StageName = 'Prospecting', CloseDate = closeDate, Amount = 2000),
            new Opportunity(Name = 'Opp Three', StageName = 'Qualification', CloseDate = closeDate, Amount = 3000)
        };
        insert opps;
    }

    @IsTest
    static void returnsOpportunitiesForStage() {
        Test.startTest();
        List<Opportunity> result = OpportunityService.getOpportunitiesByStage('Prospecting');
        Test.stopTest();

        Assert.areEqual(2, result.size(), 'Expected two Prospecting opportunities');
        for (Opportunity opp : result) {
            Assert.areEqual('Prospecting', opp.StageName, 'Stage should match');
        }
    }

    @IsTest
    static void returnsEmptyListWhenNoMatch() {
        Test.startTest();
        List<Opportunity> result = OpportunityService.getOpportunitiesByStage('Closed Won');
        Test.stopTest();

        Assert.isTrue(result.isEmpty(), 'No opportunities should match Closed Won');
    }

    @IsTest
    static void returnsEmptyListWhenBlank() {
        Test.startTest();
        List<Opportunity> blankResult = OpportunityService.getOpportunitiesByStage('   ');
        List<Opportunity> nullResult = OpportunityService.getOpportunitiesByStage(null);
        Test.stopTest();

        Assert.isTrue(blankResult.isEmpty(), 'Blank input should return empty list');
        Assert.isTrue(nullResult.isEmpty(), 'Null input should return empty list');
    }
}