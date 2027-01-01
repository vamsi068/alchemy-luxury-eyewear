import 'package:material_ui/material_ui.dart';

import '../config/supabase_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class CartCheckoutPage extends StatefulWidget {
  const CartCheckoutPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<CartCheckoutPage> createState() => _CartCheckoutPageState();
}

class _CartCheckoutPageState extends State<CartCheckoutPage> {
  final _couponCtrl = TextEditingController();
  final _nameCtrl = TextEditingController(text: 'Aarav Sharma');
  final _phoneCtrl = TextEditingController(text: '+91 98765 43210');
  final _emailCtrl = TextEditingController(text: 'aarav.sharma@gmail.com');
  final _addressCtrl = TextEditingController(
    text: '123, Fashion Street, MG Road, Bengaluru - 560001',
  );
  final _cityCtrl = TextEditingController(text: 'Bengaluru');
  final _pincodeCtrl = TextEditingController(text: '560001');
  final _upiCtrl = TextEditingController(text: 'aarav@okhdfcbank');

  String _selectedState = 'Karnataka';
  String _deliveryType = 'standard'; // 'standard' | 'express'
  String _paymentMethod = 'upi'; // 'upi' | 'card' | 'net_banking' | 'cod'
  bool _upiVerified = false;
  bool _placingOrder = false;

  static const _indianStates = [
    'Karnataka',
    'Maharashtra',
    'Delhi',
    'Tamil Nadu',
    'Telangana',
    'Gujarat',
    'Kerala',
    'West Bengal',
  ];

  @override
  void dispose() {
    _couponCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  double get _deliveryCharge {
    if (_deliveryType == 'express') return 149;
    return widget.state.cartSubtotal >= 4999 || widget.state.cartItems.isEmpty
        ? 0
        : 149;
  }

  double get _totalPayable =>
      (widget.state.cartSubtotal - widget.state.cartDiscount + _deliveryCharge)
          .clamp(0, double.infinity)
          .toDouble();

  Future<void> _applyCoupon() async {
    final (ok, msg) = await widget.state.applyCouponCode(_couponCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            ok ? AlchemyColors.successGreen : AlchemyColors.midnight,
        content: Text(msg),
      ),
    );
  }

  Future<void> _placeOrder() async {
    if (widget.state.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your shopping bag is empty.')),
      );
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your delivery name and phone.')),
      );
      return;
    }

    setState(() => _placingOrder = true);
    await widget.state.submitOrder(
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _selectedState,
      pincode: _pincodeCtrl.text.trim(),
      deliveryType: _deliveryType,
      deliveryCharge: _deliveryCharge,
      paymentMethod: _paymentMethod,
      upiId: _paymentMethod == 'upi' ? _upiCtrl.text.trim() : null,
    );
    if (mounted) {
      setState(() => _placingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final confirmation = widget.state.lastOrderConfirmation;
    final activeStep = confirmation != null ? 3 : 2;

    return Container(
      width: double.infinity,
      color: AlchemyColors.creamBg,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + 3-step checkout stepper
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 16,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '— YOUR SHOPPING BAG',
                        style: AlchemyTheme.sans(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AlchemyColors.goldDark,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Cart & ',
                              style: AlchemyTheme.serif(
                                size: 40,
                                weight: FontWeight.w700,
                                color: AlchemyColors.ink,
                              ),
                            ),
                            TextSpan(
                              text: 'Checkout',
                              style: AlchemyTheme.serif(
                                size: 40,
                                weight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                                color: AlchemyColors.goldDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Review your items, choose delivery and payment, and place your order with confidence.',
                        style: AlchemyTheme.sans(
                          size: 12.5,
                          color: AlchemyColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                  _CheckoutStepper(activeStep: activeStep),
                ],
              ),
              const SizedBox(height: 22),

              if (confirmation != null)
                _buildOrderConfirmation(confirmation)
              else if (isCompact)
                Column(
                  children: [
                    _buildCartCard(),
                    const SizedBox(height: 18),
                    _buildDeliveryAndPaymentCard(isCompact),
                    const SizedBox(height: 18),
                    _buildSummaryColumn(),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        children: [
                          _buildCartCard(),
                          const SizedBox(height: 18),
                          _buildDeliveryAndPaymentCard(isCompact),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: _buildSummaryColumn()),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartCard() {
    final items = widget.state.cartItems;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlchemyColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: AlchemyColors.goldDark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Your Cart (${widget.state.totalCartCount} Items)',
                    style: AlchemyTheme.serif(
                      size: 22,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: AlchemyColors.goldDark,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Free insured shipping on orders above ₹4,999',
                    style: AlchemyTheme.sans(
                      size: 11.5,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: AlchemyColors.borderLight),

          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 40,
                      color: AlchemyColors.inkMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your shopping bag is currently empty',
                      style: AlchemyTheme.serif(size: 22),
                    ),
                    const SizedBox(height: 12),
                    GoldPillButton(
                      label: 'Explore Collections',
                      onTap: () => widget.state.navigateTo(AppPage.collections),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(items.length, (idx) {
              final item = items[idx];
              return Column(
                children: [
                  _CartItemRow(
                    item: item,
                    onIncrement: () => widget.state.updateCartQuantity(idx, 1),
                    onDecrement: () => widget.state.updateCartQuantity(idx, -1),
                    onRemove: () => widget.state.removeCartItem(idx),
                  ),
                  if (idx < items.length - 1)
                    const Divider(height: 22, color: AlchemyColors.borderLight),
                ],
              );
            }),

          const Divider(height: 24, color: AlchemyColors.borderLight),

          // Coupon row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter coupon code (Try ALCHEMY10)',
                    isDense: true,
                    prefixIcon: Icon(
                      Icons.local_offer_outlined,
                      size: 17,
                      color: AlchemyColors.goldDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AlchemyColors.midnight,
                  foregroundColor: AlchemyColors.textOnDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _applyCoupon,
                child: Text(
                  'Apply',
                  style: AlchemyTheme.sans(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: AlchemyColors.textOnDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                '✦ Use code ALCHEMY10 for 10% off above ₹10,000',
                style: AlchemyTheme.sans(
                  size: 11.5,
                  color: AlchemyColors.goldDark,
                  weight: FontWeight.w500,
                ),
              ),
              if (widget.state.appliedCoupon != null)
                GestureDetector(
                  onTap: widget.state.removeCoupon,
                  child: Text(
                    'Remove ${widget.state.appliedCoupon!.code}',
                    style: AlchemyTheme.sans(
                      size: 11.5,
                      color: AlchemyColors.dangerRed,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => widget.state.navigateTo(AppPage.collections),
              child: Text(
                '< Continue Shopping',
                style: AlchemyTheme.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AlchemyColors.goldDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAndPaymentCard(bool isCompact) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlchemyColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AlchemyColors.goldDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Delivery Information',
                    style: AlchemyTheme.serif(
                      size: 22,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: AlchemyColors.goldDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '100% Secure Payments',
                    style: AlchemyTheme.sans(
                      size: 11.5,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 22, color: AlchemyColors.borderLight),
          isCompact
              ? Column(
                  children: [
                    _addressForm(),
                    const SizedBox(height: 18),
                    _paymentSelector(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _addressForm()),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: _paymentSelector()),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _addressForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _smallField('Full Name', _nameCtrl)),
            const SizedBox(width: 10),
            Expanded(child: _smallField('Phone Number', _phoneCtrl)),
          ],
        ),
        const SizedBox(height: 10),
        _smallField('Email Address', _emailCtrl),
        const SizedBox(height: 10),
        _smallField('Street Address', _addressCtrl),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _smallField('City', _cityCtrl)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'State',
                    style: AlchemyTheme.sans(
                      size: 11,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedState,
                    isDense: true,
                    isExpanded: true,
                    items: _indianStates
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(
                              s,
                              overflow: TextOverflow.ellipsis,
                              style: AlchemyTheme.sans(size: 12),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedState = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _smallField('Pincode', _pincodeCtrl)),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _deliveryOptionCard(
                value: 'standard',
                title: 'Standard Delivery',
                subtitle: 'Free • 2–4 Days',
                icon: Icons.local_shipping_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _deliveryOptionCard(
                value: 'express',
                title: 'Express Delivery',
                subtitle: '₹149 • Tomorrow',
                icon: Icons.bolt,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _smallField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 11,
            color: AlchemyColors.inkSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          style: AlchemyTheme.sans(size: 12.5),
          decoration: const InputDecoration(isDense: true),
        ),
      ],
    );
  }

  Widget _deliveryOptionCard({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final active = _deliveryType == value;
    return GestureDetector(
      onTap: () => setState(() => _deliveryType = value),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active ? AlchemyColors.goldSoftTint : AlchemyColors.creamBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: active ? AlchemyColors.gold : AlchemyColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              active ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 16,
              color: active ? AlchemyColors.goldDark : AlchemyColors.inkMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AlchemyTheme.sans(
                      size: 11.5,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AlchemyTheme.sans(
                      size: 10.5,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, size: 16, color: AlchemyColors.goldDark),
          ],
        ),
      ),
    );
  }

  Widget _paymentSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _paymentTile(
          value: 'upi',
          title: 'UPI',
          subtitle: 'Pay instantly via Google Pay, PhonePe, Paytm & more',
          trailingBadges: const ['GPay', 'PhonePe', 'Paytm'],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _paymentTile(
                value: 'card',
                title: 'Credit / Debit Card',
                subtitle: 'Visa, Mastercard, RuPay',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _paymentTile(
                value: 'cod',
                title: 'Net Banking / COD',
                subtitle: 'All major banks & COD',
              ),
            ),
          ],
        ),
        if (_paymentMethod == 'upi') ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AlchemyColors.creamBg,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AlchemyColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your UPI ID',
                  style: AlchemyTheme.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: AlchemyColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _upiCtrl,
                        style: AlchemyTheme.sans(size: 12.5),
                        decoration: const InputDecoration(isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        setState(() => _upiVerified = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AlchemyColors.successGreen,
                            content: Text('UPI ID ${_upiCtrl.text} verified'),
                          ),
                        );
                      },
                      child: Text(
                        _upiVerified ? 'Verified ✓' : 'Verify',
                        style: AlchemyTheme.sans(
                          size: 12,
                          weight: FontWeight.w700,
                          color: _upiVerified
                              ? AlchemyColors.successGreen
                              : AlchemyColors.goldDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'A collect request will be sent to this UPI ID.',
                  style: AlchemyTheme.sans(
                    size: 10.5,
                    color: AlchemyColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _paymentTile({
    required String value,
    required String title,
    required String subtitle,
    List<String> trailingBadges = const [],
  }) {
    final active = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: active ? AlchemyColors.goldSoftTint : AlchemyColors.creamBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: active ? AlchemyColors.gold : AlchemyColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              active ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 16,
              color: active ? AlchemyColors.goldDark : AlchemyColors.inkMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AlchemyTheme.sans(
                      size: 12,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AlchemyTheme.sans(
                      size: 10,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailingBadges.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: trailingBadges
                    .map(
                      (b) => Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AlchemyColors.borderLight),
                        ),
                        child: Text(
                          b,
                          style: AlchemyTheme.sans(
                            size: 9,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryColumn() {
    final subtotal = widget.state.cartSubtotal;
    final discount = widget.state.cartDiscount;
    final coupon = widget.state.appliedCoupon;

    return Column(
      children: [
        // Order Summary Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AlchemyColors.cardWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AlchemyColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Summary',
                style: AlchemyTheme.serif(size: 24, weight: FontWeight.w700),
              ),
              const Divider(height: 22, color: AlchemyColors.borderLight),
              _summaryLine(
                'Subtotal (${widget.state.totalCartCount} Items)',
                AlchemyTheme.formatInr(subtotal),
              ),
              if (discount > 0 && coupon != null)
                _summaryLine(
                  'Discount (${coupon.code})',
                  AlchemyTheme.formatInr(-discount),
                  valueColor: AlchemyColors.successGreen,
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery Charges',
                      style: AlchemyTheme.sans(
                        size: 12.5,
                        color: AlchemyColors.inkSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _deliveryCharge == 0
                              ? 'FREE'
                              : AlchemyTheme.formatInr(_deliveryCharge),
                          style: AlchemyTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: _deliveryCharge == 0
                                ? AlchemyColors.successGreen
                                : AlchemyColors.ink,
                          ),
                        ),
                        if (_deliveryCharge == 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            '₹149',
                            style: AlchemyTheme.sans(
                              size: 11.5,
                              color: AlchemyColors.inkMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              _summaryLine('Taxes (Inclusive)', 'Included'),
              const Divider(height: 24, color: AlchemyColors.borderLight),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount',
                    style: AlchemyTheme.sans(
                      size: 15,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AlchemyTheme.formatInr(_totalPayable),
                    style: AlchemyTheme.sans(
                      size: 22,
                      weight: FontWeight.w800,
                      color: AlchemyColors.goldDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: 10,
                runSpacing: 8,
                children: [
                  _summaryBadge(Icons.verified_outlined, '100%\nGenuine Brands'),
                  _summaryBadge(Icons.autorenew, '7-Day\nEasy Returns'),
                  _summaryBadge(Icons.lock_outline, 'Secure\nCheckout'),
                ],
              ),
              const SizedBox(height: 18),
              GoldPillButton(
                label: _placingOrder ? 'Placing Order...' : 'Place Order',
                trailingIcon: Icons.arrow_forward,
                leadingIcon: Icons.lock_outline,
                fullWidth: true,
                verticalPadding: 14,
                onTap: _placingOrder ? null : _placeOrder,
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'UPI  •  Cards  •  Net Banking  •  COD Accepted',
                  style: AlchemyTheme.sans(
                    size: 10.5,
                    color: AlchemyColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Complimentary Case Dark Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AlchemyColors.heroDarkGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AlchemyColors.gold.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              const AlchemyImage(
                url:
                    'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=400&q=80',
                width: 82,
                height: 64,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                darkFallback: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Complimentary',
                      style: AlchemyTheme.serif(
                        size: 18,
                        fontStyle: FontStyle.italic,
                        color: AlchemyColors.goldLight,
                      ),
                    ),
                    Text(
                      'Premium Case & Cleaning Kit',
                      style: AlchemyTheme.sans(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: AlchemyColors.textOnDark,
                      ),
                    ),
                    Text(
                      'worth ₹999 with every order.',
                      style: AlchemyTheme.sans(
                        size: 11,
                        color: AlchemyColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Need help strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AlchemyColors.cardWhite,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AlchemyColors.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.headset_mic_outlined,
                size: 16,
                color: AlchemyColors.goldDark,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Need help? Call us at ${SupabaseConfig.phone}',
                  overflow: TextOverflow.ellipsis,
                  style: AlchemyTheme.sans(
                    size: 12,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AlchemyTheme.sans(
              size: 12.5,
              color: valueColor ?? AlchemyColors.inkSecondary,
            ),
          ),
          Text(
            value,
            style: AlchemyTheme.sans(
              size: 13,
              weight: FontWeight.w700,
              color: valueColor ?? AlchemyColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryBadge(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AlchemyColors.goldDark),
        const SizedBox(width: 5),
        Text(
          text,
          style: AlchemyTheme.sans(
            size: 10,
            color: AlchemyColors.inkSecondary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderConfirmation(OrderConfirmation conf) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlchemyColors.gold.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AlchemyColors.successGreen.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              size: 46,
              color: AlchemyColors.successGreen,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Order Confirmed!',
            style: AlchemyTheme.serif(size: 34, weight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Thank you, ${conf.customerName}. Your Alchemy Luxury Eyewear order ${conf.orderNumber} is confirmed.',
            textAlign: TextAlign.center,
            style: AlchemyTheme.sans(
              size: 13.5,
              color: AlchemyColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Total Paid: ${AlchemyTheme.formatInr(conf.totalAmount)}  •  Payment: ${conf.paymentMethod.toUpperCase()}  •  ${conf.deliveryType == 'express' ? 'Express Delivery' : 'Standard Delivery'}',
            style: AlchemyTheme.sans(
              size: 13,
              weight: FontWeight.w700,
              color: AlchemyColors.goldDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            conf.syncedToSupabase
                ? 'Synced to Supabase orders & order_items tables.'
                : 'Confirmed locally (run supabase/schema.sql in Supabase SQL Editor to persist remotely).',
            style: AlchemyTheme.sans(
              size: 11.5,
              color: conf.syncedToSupabase
                  ? AlchemyColors.successGreen
                  : AlchemyColors.inkMuted,
            ),
          ),
          const SizedBox(height: 22),
          GoldPillButton(
            label: 'Continue Shopping',
            trailingIcon: Icons.arrow_forward,
            onTap: () => widget.state.navigateTo(AppPage.collections),
          ),
        ],
      ),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  const _CheckoutStepper({required this.activeStep});
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepNode(1, 'Cart', completed: activeStep > 1, active: activeStep == 1),
        _line(),
        _stepNode(
          2,
          'Checkout',
          completed: activeStep > 2,
          active: activeStep == 2,
        ),
        _line(),
        _stepNode(3, 'Confirmation', completed: false, active: activeStep == 3),
      ],
    );
  }

  Widget _stepNode(
    int num,
    String label, {
    required bool completed,
    required bool active,
  }) {
    final highlighted = completed || active;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: highlighted ? AlchemyColors.gold : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted ? AlchemyColors.gold : AlchemyColors.inkMuted,
            ),
          ),
          child: completed
              ? const Icon(Icons.check, size: 13, color: Colors.white)
              : Text(
                  '$num',
                  style: AlchemyTheme.sans(
                    size: 11,
                    weight: FontWeight.w700,
                    color: highlighted ? Colors.white : AlchemyColors.inkMuted,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 12,
            weight: highlighted ? FontWeight.w700 : FontWeight.w500,
            color: highlighted ? AlchemyColors.ink : AlchemyColors.inkMuted,
          ),
        ),
      ],
    );
  }

  Widget _line() {
    return Container(
      width: 34,
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: AlchemyColors.borderLight,
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItemModel item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AlchemyImage(
          url: item.imageUrl,
          width: 96,
          height: 74,
          borderRadius: BorderRadius.circular(9),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.brandName,
                style: AlchemyTheme.sans(
                  size: 10,
                  weight: FontWeight.w700,
                  color: AlchemyColors.goldDark,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                item.productName,
                style: AlchemyTheme.serif(
                  size: 20,
                  weight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.variantLabel,
                style: AlchemyTheme.sans(
                  size: 11.5,
                  color: AlchemyColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AlchemyColors.goldSoftTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '● In Stock',
                  style: AlchemyTheme.sans(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AlchemyColors.goldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AlchemyTheme.formatInr(item.lineTotal),
              style: AlchemyTheme.sans(
                size: 16,
                weight: FontWeight.w800,
              ),
            ),
            if (item.mrp > item.unitPrice)
              Text(
                AlchemyTheme.formatInr(item.mrp * item.quantity),
                style: AlchemyTheme.sans(
                  size: 11.5,
                  color: AlchemyColors.inkMuted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AlchemyColors.creamBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AlchemyColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      _qtyBtn(Icons.remove, onDecrement),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '${item.quantity}',
                          style: AlchemyTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _qtyBtn(Icons.add, onIncrement),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: onRemove,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline,
                        size: 15,
                        color: AlchemyColors.inkMuted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Remove',
                        style: AlchemyTheme.sans(
                          size: 11.5,
                          color: AlchemyColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        child: Icon(icon, size: 13, color: AlchemyColors.ink),
      ),
    );
  }
}
