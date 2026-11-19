@IsTest
private class OpportunityDiscountServiceTest {

    // This is the ONLY test method, so coverage stays low (roughly 20%).
    // It passes, but it only exercises the Gold branch of calculateDiscount.
    @IsTest
    static void testGoldDiscount() {
        Test.startTest();
        Decimal result = OpportunityDiscountService.calculateDiscount(1000, 'Gold');
        Test.stopTest();

        System.assertEquals(200, result, 'Gold tier should get a 20% discount');
    }

    // Not covered by any test:
    // - null or zero amount path
    // - Silver and Bronze branches
    // - unknown tier (rate stays 0)
    // - applyDiscountToOpportunities (SOQL, loop, DML)
    // - getTierLabel (all four branches)
}