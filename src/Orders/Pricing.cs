namespace Orders;

public static class Pricing
{
    public static decimal Total(decimal unit, int qty) => unit * qty;
}
