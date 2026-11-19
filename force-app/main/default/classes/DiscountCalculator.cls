/**
 * Sample class used to verify the Apex Tests quality gate (After Commit).
 * Pure logic, no SOQL or DML, so it behaves the same in every org.
 */
public with sharing class DiscountCalculator {

    public class DiscountException extends Exception {}

    @TestVisible private static final Decimal TIER_1_THRESHOLD = 10000;
    @TestVisible private static final Decimal TIER_2_THRESHOLD = 50000;
    @TestVisible private static final Decimal TIER_3_THRESHOLD = 100000;

    /**
     * Returns the discount percentage for a given order amount.
     * @param amount order amount, must be zero or greater
     * @return discount percentage (0, 5, 10 or 15)
     */
    public static Decimal calculateDiscountPercent(Decimal amount) {
        validateAmount(amount);

        if (amount >= TIER_3_THRESHOLD) {
            return 15;
        }
        if (amount >= TIER_2_THRESHOLD) {
            return 10;
        }
        if (amount >= TIER_1_THRESHOLD) {
            return 5;
        }
        return 0;
    }

    /**
     * Returns the amount after the discount is applied, rounded to 2 decimals.
     */
    public static Decimal applyDiscount(Decimal amount) {
        Decimal percent = calculateDiscountPercent(amount);
        Decimal discountValue = (amount * percent) / 100;
        return (amount - discountValue).setScale(2);
    }

    /**
     * Bulk-safe version. Processes a list of amounts in a single call.
     */
    public static List<Decimal> applyDiscounts(List<Decimal> amounts) {
        List<Decimal> results = new List<Decimal>();
        if (amounts == null) {
            return results;
        }
        for (Decimal amount : amounts) {
            results.add(applyDiscount(amount));
        }
        return results;
    }

    private static void validateAmount(Decimal amount) {
        if (amount == null) {
            throw new DiscountException('Amount is required.');
        }
        if (amount < 0) {
            throw new DiscountException('Amount must be zero or greater.');
        }
    }
}