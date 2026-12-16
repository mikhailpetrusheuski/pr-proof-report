using Orders;
using Xunit;

public class PricingTests
{
    [Fact] public void Total_multiplies() => Assert.Equal(30m, Pricing.Total(10m, 3));
}
