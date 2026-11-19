/**
 * Sample class used to verify the Apex Tests quality gate with LOW coverage.
 * Pure logic, no SOQL or DML. The companion test class intentionally
 * covers only a small part of this class.
 */
public with sharing class ShippingCostCalculator {

    /**
     * Returns the base shipping cost for a given weight in kg.
     */
    public static Decimal getShippingBase(Decimal weightKg) {
        if (weightKg == null || weightKg <= 0) {
            return 0;
        }
        if (weightKg <= 5) {
            return 10;
        }
        if (weightKg <= 20) {
            return 25;
        }
        return 60;
    }

    /**
     * Returns a surcharge based on the destination region.
     */
    public static Decimal getRegionSurcharge(String region) {
        if (region == 'EU') {
            return 5;
        }
        if (region == 'ASIA') {
            return 12;
        }
        if (region == 'US') {
            return 8;
        }
        return 0;
    }

    /**
     * Returns the total shipping cost, with an express multiplier if needed.
     */
    public static Decimal calculateTotal(Decimal weightKg, String region, Boolean isExpress) {
        Decimal total = getShippingBase(weightKg) + getRegionSurcharge(region);
        if (isExpress == true) {
            total = total * 1.5;
        }
        return total.setScale(2);
    }

    /**
     * Returns a label for the shipping cost tier.
     */
    public static String describeTier(Decimal cost) {
        if (cost >= 100) {
            return 'Premium';
        }
        if (cost >= 50) {
            return 'Standard';
        }
        return 'Basic';
    }
}