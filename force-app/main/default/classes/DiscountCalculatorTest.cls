/**
 * Test class for DiscountCalculator.
 * Covers every branch, both exception paths and a bulk scenario.
 */
@IsTest
private class DiscountCalculatorTest {

    @IsTest
    static void shouldReturnNoDiscountBelowFirstThreshold() {
        Test.startTest();
        Decimal percent = DiscountCalculator.calculateDiscountPercent(9999.99);
        Test.stopTest();

        Assert.areEqual(0.0, percent, 'No discount expected below 10,000');
    }

    @IsTest
    static void shouldReturnFivePercentAtFirstThreshold() {
        Decimal percent = DiscountCalculator.calculateDiscountPercent(10000);
        Assert.areEqual(5.0, percent, '5 percent expected at 10,000');
    }

    @IsTest
    static void shouldReturnTenPercentAtSecondThreshold() {
        Decimal percent = DiscountCalculator.calculateDiscountPercent(50000);
        Assert.areEqual(10.0, percent, '10 percent expected at 50,000');
    }

    @IsTest
    static void shouldReturnFifteenPercentAtThirdThreshold() {
        Decimal percent = DiscountCalculator.calculateDiscountPercent(100000);
        Assert.areEqual(15.0, percent, '15 percent expected at 100,000');
    }

    @IsTest
    static void shouldApplyDiscountToAmount() {
        Decimal result = DiscountCalculator.applyDiscount(100000);
        Assert.areEqual(85000.00, result, '15 percent off 100,000 should be 85,000');
    }

    @IsTest
    static void shouldThrowWhenAmountIsNull() {
        try {
            DiscountCalculator.calculateDiscountPercent(null);
            Assert.fail('Expected a DiscountException for a null amount');
        } catch (DiscountCalculator.DiscountException e) {
            Assert.areEqual('Amount is required.', e.getMessage());
        }
    }

    @IsTest
    static void shouldThrowWhenAmountIsNegative() {
        try {
            DiscountCalculator.applyDiscount(-1);
            Assert.fail('Expected a DiscountException for a negative amount');
        } catch (DiscountCalculator.DiscountException e) {
            Assert.areEqual('Amount must be zero or greater.', e.getMessage());
        }
    }

    @IsTest
    static void shouldHandleNullListAsEmptyResult() {
        List<Decimal> results = DiscountCalculator.applyDiscounts(null);
        Assert.isTrue(results.isEmpty(), 'A null list should return an empty list');
    }

    @IsTest
    static void shouldProcessBulkAmounts() {
        List<Decimal> amounts = new List<Decimal>();
        for (Integer i = 0; i < 200; i++) {
            amounts.add(100000);
        }

        Test.startTest();
        List<Decimal> results = DiscountCalculator.applyDiscounts(amounts);
        Test.stopTest();

        Assert.areEqual(200, results.size(), 'All amounts should be processed');
        Assert.areEqual(85000.00, results[0]);
        Assert.areEqual(85000.00, results[199]);
    }
}