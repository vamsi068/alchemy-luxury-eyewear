import 'package:material_ui/material_ui.dart';

import '../config/supabase_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = '11:30 AM';
  String _selectedStore = 'Alchemy - MG Road, Bengaluru';
  String _selectedService = 'Eye Test + Consultation';
  bool _agreed = true;
  bool _submitting = false;
  double _mapZoom = 1.0;

  static const _timeSlots = [
    '10:30 AM',
    '11:30 AM',
    '12:30 PM',
    '02:00 PM',
    '04:00 PM',
    '05:30 PM',
    '07:00 PM',
  ];

  static const _stores = [
    'Alchemy - MG Road, Bengaluru',
    'Alchemy - Indiranagar, Bengaluru',
    'Alchemy - UB City Lounge, Bengaluru',
  ];

  static const _services = [
    'Eye Test + Consultation',
    'New Prescription Eyeglasses',
    'Luxury Sunglasses Styling',
    'Contact Lens Fitting',
    'Frame Adjustment & Repair',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to be contacted regarding your appointment.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final booking = EyeTestBooking(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      preferredDate: _selectedDate,
      preferredTime: _selectedTime,
      storeLocation: _selectedStore,
      serviceType: _selectedService,
      message: _messageCtrl.text.trim(),
      agreedContact: _agreed,
    );

    final (ref, synced) = await widget.state.submitEyeTestBooking(booking);
    if (!mounted) return;
    setState(() => _submitting = false);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AlchemyColors.creamBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: AlchemyColors.successGreen,
              size: 26,
            ),
            const SizedBox(width: 10),
            Text(
              'Eye Test Booked',
              style: AlchemyTheme.serif(size: 26, weight: FontWeight.w700),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thank you, ${booking.fullName}! Your complimentary computerized eye test is scheduled.',
              style: AlchemyTheme.sans(size: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            _confirmRow('Booking Ref', ref),
            _confirmRow('Store', booking.storeLocation),
            _confirmRow(
              'Date & Time',
              '${_formatDate(booking.preferredDate)} • ${booking.preferredTime}',
            ),
            _confirmRow('Service', booking.serviceType),
            const SizedBox(height: 8),
            Text(
              synced
                  ? 'Saved to Supabase eye_test_bookings table.'
                  : 'Confirmed locally (run supabase/schema.sql to sync to Supabase).',
              style: AlchemyTheme.sans(
                size: 11,
                color: synced
                    ? AlchemyColors.successGreen
                    : AlchemyColors.inkMuted,
              ),
            ),
          ],
        ),
        actions: [
          GoldPillButton(
            label: 'Done',
            verticalPadding: 9,
            onTap: () {
              Navigator.of(ctx).pop();
              _nameCtrl.clear();
              _phoneCtrl.clear();
              _messageCtrl.clear();
            },
          ),
        ],
      ),
    );
  }

  Widget _confirmRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              '$k:',
              style: AlchemyTheme.sans(
                size: 12,
                weight: FontWeight.w700,
                color: AlchemyColors.inkSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: AlchemyTheme.sans(size: 12, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 940;

    return Column(
      children: [
        _buildHero(context),
        Container(
          width: double.infinity,
          color: AlchemyColors.creamBg,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: isCompact
                  ? Column(
                      children: [
                        _buildBookingCard(context),
                        const SizedBox(height: 20),
                        _buildRightStorePanel(),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _buildBookingCard(context)),
                        const SizedBox(width: 24),
                        Expanded(flex: 4, child: _buildRightStorePanel()),
                      ],
                    ),
            ),
          ),
        ),
        const SharedTrustStrip(
          items: [
            (
              Icons.verified_user_outlined,
              'Genuine Brands',
              '100% authentic eyewear from the world\'s leading luxury brands.'
            ),
            (
              Icons.visibility_outlined,
              'Free Eye Test',
              'Comprehensive computerized examination by certified optometrists.'
            ),
            (
              Icons.diamond_outlined,
              'Premium Quality',
              'Handpicked collections with superior craftsmanship and comfort.'
            ),
            (
              Icons.support_agent_outlined,
              'After-Sales Support',
              'Dedicated service for repairs, adjustments and vision care.'
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 820;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AlchemyColors.heroDarkGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.56,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.black],
                    stops: [0.0, 0.35],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: const Opacity(
                    opacity: 0.65,
                    child: AlchemyImage(
                      url:
                          'https://images.unsplash.com/photo-1509695507497-903c140c43b0?auto=format&fit=crop&w=1200&q=80',
                      darkFallback: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 38,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Home  >  Contact',
                            style: AlchemyTheme.sans(
                              size: 11,
                              color: AlchemyColors.textOnDarkMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '— GET IN TOUCH',
                            style: AlchemyTheme.sans(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: AlchemyColors.goldLight,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Contact &',
                            style: AlchemyTheme.serif(
                              size: isCompact ? 38 : 48,
                              weight: FontWeight.w600,
                              color: AlchemyColors.textOnDark,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            'Book Eye Test',
                            style: AlchemyTheme.serif(
                              size: isCompact ? 38 : 48,
                              weight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                              color: AlchemyColors.goldLight,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Text(
                              'We\'re here to help. Visit our store, call us, or book a complimentary eye examination with our expert optometrists.',
                              style: AlchemyTheme.sans(
                                size: 13,
                                color: AlchemyColors.textOnDarkMuted,
                                height: 1.55,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _heroPill(Icons.verified_user_outlined, '100% Genuine Brands'),
                              _heroPill(Icons.diamond_outlined, 'Premium Quality'),
                              _heroPill(Icons.visibility_outlined, 'Expert Eye Care'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isCompact)
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AlchemyColors.midnight
                                  .withValues(alpha: 0.86),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    AlchemyColors.gold.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.biotech_outlined,
                                  color: AlchemyColors.goldLight,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Free Eye Test',
                                      style: AlchemyTheme.sans(
                                        size: 12.5,
                                        weight: FontWeight.w700,
                                        color: AlchemyColors.textOnDark,
                                      ),
                                    ),
                                    Text(
                                      'Comprehensive computerized\neye examination',
                                      style: AlchemyTheme.sans(
                                        size: 10.5,
                                        color: AlchemyColors.textOnDarkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroPill(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AlchemyColors.goldLight),
        const SizedBox(width: 5),
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 11.5,
            color: AlchemyColors.textOnDarkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(BuildContext context) {
    final showSidePhoto = MediaQuery.sizeOf(context).width >= 680;

    return Container(
      padding: const EdgeInsets.all(22),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 7,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_outlined,
                        size: 15,
                        color: AlchemyColors.goldDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'BOOK AN APPOINTMENT',
                        style: AlchemyTheme.sans(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AlchemyColors.goldDark,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Book Your Free Eye Test',
                    style: AlchemyTheme.serif(
                      size: 30,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fill in your details and our team will confirm your appointment shortly.',
                    style: AlchemyTheme.sans(
                      size: 12.5,
                      color: AlchemyColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _labeledField(
                          'Full Name *',
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Enter your full name',
                              prefixIcon: Icon(Icons.person_outline, size: 17),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _labeledField(
                          'Phone Number *',
                          TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: 'Enter your phone number',
                              prefixIcon: Icon(Icons.phone_outlined, size: 17),
                            ),
                            validator: (v) => (v == null || v.trim().length < 8)
                                ? 'Valid phone required'
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _labeledField(
                          'Preferred Date *',
                          InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                prefixIcon:
                                    Icon(Icons.calendar_today_outlined, size: 16),
                              ),
                              child: Text(
                                _formatDate(_selectedDate),
                                style: AlchemyTheme.sans(size: 13),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _labeledField(
                          'Preferred Time *',
                          DropdownButtonFormField<String>(
                            initialValue: _selectedTime,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.access_time, size: 17),
                            ),
                            items: _timeSlots
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t, style: AlchemyTheme.sans(size: 13)),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedTime = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _labeledField(
                          'Select Store',
                          DropdownButtonFormField<String>(
                            initialValue: _selectedStore,
                            isExpanded: true,
                            items: _stores
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      s,
                                      overflow: TextOverflow.ellipsis,
                                      style: AlchemyTheme.sans(size: 12.5),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedStore = v);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _labeledField(
                          'What are you looking for?',
                          DropdownButtonFormField<String>(
                            initialValue: _selectedService,
                            isExpanded: true,
                            items: _services
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      s,
                                      overflow: TextOverflow.ellipsis,
                                      style: AlchemyTheme.sans(size: 12.5),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedService = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _labeledField(
                    'Message (Optional)',
                    TextFormField(
                      controller: _messageCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Any specific concern? (e.g. new glasses, eye checkup, contact lenses...)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreed,
                        activeColor: AlchemyColors.gold,
                        checkColor: AlchemyColors.midnight,
                        onChanged: (v) => setState(() => _agreed = v ?? false),
                      ),
                      Expanded(
                        child: Text(
                          'I agree to be contacted by Alchemy Luxury Eyewear regarding my appointment.',
                          style: AlchemyTheme.sans(
                            size: 11.5,
                            color: AlchemyColors.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GoldPillButton(
                    label: _submitting ? 'Confirming...' : 'Book Eye Test',
                    trailingIcon: Icons.arrow_forward,
                    fullWidth: true,
                    onTap: _submitting ? null : _submitBooking,
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      '★ Free eye test  |  No obligation  |  Takes approx. 20 minutes',
                      style: AlchemyTheme.sans(
                        size: 11,
                        color: AlchemyColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showSidePhoto) ...[
            const SizedBox(width: 20),
            const Expanded(
              flex: 4,
              child: AlchemyImage(
                url:
                    'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=700&q=80',
                height: 410,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _labeledField(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 11.5,
            weight: FontWeight.w600,
            color: AlchemyColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        field,
      ],
    );
  }

  Widget _buildRightStorePanel() {
    return Column(
      children: [
        // Dark Store Info Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AlchemyColors.midnight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AlchemyColors.gold.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: AlchemyColors.goldLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Store Information',
                      overflow: TextOverflow.ellipsis,
                      style: AlchemyTheme.serif(
                        size: 22,
                        weight: FontWeight.w700,
                        color: AlchemyColors.textOnDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _storeInfoRow(
                Icons.location_on_outlined,
                'Visit Our Store',
                SupabaseConfig.address,
                trailing: 'Get Directions →',
              ),
              const Divider(height: 22, color: AlchemyColors.darkBorder),
              _storeInfoRow(
                Icons.phone_outlined,
                'Call Us',
                '${SupabaseConfig.phone}\n${SupabaseConfig.timings}',
              ),
              const Divider(height: 22, color: AlchemyColors.darkBorder),
              _storeInfoRow(
                Icons.mail_outline,
                'Email Us',
                '${SupabaseConfig.email}\nWe reply within 24 hours',
              ),
              const Divider(height: 22, color: AlchemyColors.darkBorder),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _storeInfoRow(
                      Icons.access_time,
                      'Store Timings',
                      'Monday – Friday: 10:00 AM – 9:00 PM\nSaturday: 10:00 AM – 9:00 PM\nSunday: 11:00 AM – 8:00 PM',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AlchemyColors.successGreen.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            AlchemyColors.successGreen.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      '● Open Now',
                      style: AlchemyTheme.sans(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: const Color(0xFF5EE09B),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Call Now + Chat on WhatsApp
        Row(
          children: [
            Expanded(
              child: DarkPillButton(
                label: 'Call Now',
                leadingIcon: Icons.phone,
                fullWidth: true,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Calling ${SupabaseConfig.phone}...'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AlchemyColors.whatsappGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                icon: const Icon(Icons.chat, size: 16),
                label: Text(
                  'Chat on WhatsApp',
                  style: AlchemyTheme.sans(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening WhatsApp chat with Alchemy Bengaluru...'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Stylized MG Road Interactive Map
        Container(
          height: 175,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFEBE8E0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AlchemyColors.borderLight),
          ),
          child: Stack(
            children: [
              Transform.scale(
                scale: _mapZoom,
                child: CustomPaint(
                  size: const Size(double.infinity, 175),
                  painter: _StylizedMapPainter(),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AlchemyColors.midnight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AlchemyColors.goldLight,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Text(
                        'A',
                        style: AlchemyTheme.serif(
                          size: 18,
                          weight: FontWeight.w700,
                          color: AlchemyColors.goldLight,
                          height: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ALCHEMY Luxury Eyewear • MG Road',
                        style: AlchemyTheme.sans(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AlchemyColors.midnight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Column(
                  children: [
                    _mapZoomBtn(Icons.add, () {
                      setState(() => _mapZoom = (_mapZoom + 0.15).clamp(1.0, 1.6));
                    }),
                    const SizedBox(height: 4),
                    _mapZoomBtn(Icons.remove, () {
                      setState(() => _mapZoom = (_mapZoom - 0.15).clamp(1.0, 1.6));
                    }),
                  ],
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Text(
                    'View larger map',
                    style: AlchemyTheme.sans(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: AlchemyColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mapZoomBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(icon, size: 15, color: AlchemyColors.ink),
      ),
    );
  }

  Widget _storeInfoRow(
    IconData icon,
    String title,
    String body, {
    String? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AlchemyColors.goldLight),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(
                    title,
                    style: AlchemyTheme.sans(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AlchemyColors.textOnDark,
                    ),
                  ),
                  if (trailing != null)
                    Text(
                      trailing,
                      style: AlchemyTheme.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AlchemyColors.goldLight,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: AlchemyTheme.sans(
                  size: 11.5,
                  color: AlchemyColors.textOnDarkMuted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StylizedMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD5E3C8);
    final roadMain = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final roadAccent = Paint()
      ..color = const Color(0xFFF3D999)
      ..strokeWidth = 6;
    final gridPaint = Paint()
      ..color = const Color(0xFFDDD8CE)
      ..strokeWidth = 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.12, 95, 75),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, size.height * 0.56, 90, 62),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    canvas.drawLine(
      Offset(0, size.height * 0.35),
      Offset(size.width, size.height * 0.72),
      roadMain,
    );
    canvas.drawLine(
      Offset(size.width * 0.25, size.height),
      Offset(size.width * 0.78, 0),
      roadAccent,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width * 0.6, 0),
      gridPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
