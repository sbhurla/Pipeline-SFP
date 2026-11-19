/**
 * Test class for ShippingCostCalculator.
 * INTENTIONALLY INCOMPLETE: it only covers getShippingBase and one branch
 * of getRegionSurcharge. calculateTotal and describeTier are not tested,
 * so overall coverage stays well below an 80 percent threshold.
 * All tests pass, so only the coverage criterion should fail.
 */
@IsTest
private class ShippingCostCalculatorTest {

    @IsTest
    static void shouldReturnZeroForNullWeight() {
        Decimal cost = ShippingCostCalculator.getShippingBase(null);
        Assert.areEqual(0, cost, 'Null weight should cost 0');
    }

    @IsTest
    static void shouldReturnLightPackageBase() {
        Decimal cost = ShippingCostCalculator.getShippingBase(3);
        Assert.areEqual(10, cost, 'Packages up to 5 kg should cost 10');
    }

    @IsTest
    static void shouldReturnMediumPackageBase() {
        Decimal cost = ShippingCostCalculator.getShippingBase(10);
        Assert.areEqual(25, cost, 'Packages up to 20 kg should cost 25');
    }

    @IsTest
    static void shouldReturnEuSurcharge() {
        Decimal surcharge = ShippingCostCalculator.getRegionSurcharge('EU');
        Assert.areEqual(5, surcharge, 'EU surcharge should be 5');
    }
}