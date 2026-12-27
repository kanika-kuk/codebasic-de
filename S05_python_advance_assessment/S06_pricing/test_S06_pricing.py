"""
test_S06_pricing.py
1) pytest tests for Booknest's small money functions (for the testing task).
2) Each function has its own test function, which checks for expected output given specific input.
3) Edge cases are also tested to ensure the functions behave correctly under various scenarios.

"""
from S06_pricing import member_price, add_gst, delivery_fee, loyalty_points


# 1. Member price tests
# 10 percent discount on 1000 should give 900.0
def test_member_price():
    assert member_price(1000, 10) == 900.0

# Edge cases for member_price with 0% discount
def test_zero_discount():
    assert member_price(1000, 0) == 1000.0

# Edge case for member_price with 100% discount
def test_full_discount():
    assert member_price(1000, 100) == 0.0


# 2. GST tests
# Test default GST rate of 5%
def test_add_gst():
    assert add_gst(1000) == 1050.0

# Edge case for add_gst with 18% GST
def test_add_gst_18():
    assert add_gst(1000, 18) == 1180.0


# 3. Delivery fee tests
# Edge cases for delivery_fee below threshold values
def test_delivery_fee_below_threshold():
    assert delivery_fee(499.99) == 40

# Edge cases for delivery_fee at threshold values
def test_delivery_fee_at_threshold(): 
    assert delivery_fee(500) == 0

# Edge cases for delivery_fee above threshold values
def test_delivery_fee_above_threshold():
    assert delivery_fee(500.01) == 0


# 4. Loyalty points tests
# Edge cases for loyalty_points above threshold values
def test_above_loyalty_points():
    assert loyalty_points(950) == 9


# Edge cases for loyalty_points below threshold values
def test_below_loyalty_points():    
    assert loyalty_points(99) == 0


# Edge cases for loyalty_points at threshold values
def test_exact_loyalty_points():    
    assert loyalty_points(100) == 1
