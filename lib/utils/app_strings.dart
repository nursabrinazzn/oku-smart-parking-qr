import 'package:flutter/material.dart';

class AppStrings {
  // Global language state: 'en' for English, 'ms' for Bahasa Melayu
  static final ValueNotifier<String> lang = ValueNotifier<String>('en');

  static bool get isBM => lang.value == 'ms';

  static void toggleLanguage() {
    lang.value = (lang.value == 'en') ? 'ms' : 'en';
  }

  static String tr(String key) {
    final map = _translations[lang.value] ?? _translations['en']!;
    return map[key] ?? _translations['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // Role Selection & Login
      'welcome': 'Welcome!',
      'select_role': 'Please select your role',
      'oku_user': 'OKU User',
      'oku_user_sub': 'Register, scan QR, park your vehicle',
      'security': 'Security Personnel',
      'security_sub': 'Monitor slots, manage guest entries, verify plates',
      'admin': 'Administrator',
      'admin_portal': 'Admin Portal Login',
      'login_as': 'Login as',
      'enter_credentials': 'Enter your credentials',
      'email': 'Email',
      'password': 'Password',
      'forgot_password': 'Forgot Password?',
      'no_account': "Don't have an account?",
      'register_here': 'Register Here',
      'enter_both': 'Please enter both email and password.',
      'enter_email_first': 'Please enter your email address first.',
      'reset_sent':
          'If an account exists for this email, a password reset link will be sent.',
      'reset_sending': 'Sending reset link...',
      'reset_user_not_found': 'No account is registered with this email.',
      'reset_disabled':
          'Password reset is not enabled for this Firebase project.',
      'reset_too_many': 'Too many requests. Please wait and try again.',
      'reset_network_error': 'Network error. Check your connection and retry.',
      'reset_failed':
          'Unable to send a password reset email. Please try again.',

      // Register
      'register_account': 'Register Account',
      'full_name': 'Full Name *',
      'oku_id': 'OKU ID *',
      'phone': 'Phone Number *',
      'upload_oku_card': 'Upload OKU Card Photo *',
      'register_btn': 'REGISTER',
      'fill_required': 'Please fill in all required fields.',
      'full_name_required': 'Please enter your full name.',
      'oku_id_required': 'Please enter your OKU ID.',
      'oku_id_hint':
          '2 capital letters followed by 12 digits (e.g. LD110112000833).',
      'oku_id_invalid_format':
          'OKU ID must have 2 letters followed by 12 digits.',
      'phone_required': 'Please enter your phone number.',
      'email_required': 'Please enter your email address.',
      'email_invalid': 'Enter a valid email address (e.g. name@example.com).',
      'password_required': 'Please enter a password.',
      'password_hint': 'At least 6 characters.',
      'password_min_length': 'Password must be at least 6 characters.',
      'confirm_password': 'Confirm Password *',
      'confirm_password_required': 'Please confirm your password.',
      'password_mismatch': 'Passwords do not match.',
      'upload_card_req': 'Please upload your OKU Card.',
      'reg_success': 'Registration successful! Waiting for admin approval.',

      // User Dashboard
      'dashboard': 'Dashboard',
      'welcome_user': 'Welcome',
      'verified': '✅ Verified',
      'pending_approval': '⏳ Pending Approval',
      'rejected': '❌ Rejected',
      'parking_at': 'Parking at',
      'vehicle': 'Vehicle',
      'check_out': 'CHECK OUT',
      'checkout_btn': 'Check Out',
      'checkout_msg':
          'Checked out! Please exit — gate will close in 5 seconds.',
      'scan_qr': 'Scan QR\nat Slot',
      'my_vehicles': 'My Vehicles',
      'add_vehicle': 'Add Vehicle',
      'history': 'History',
      'logout': 'Logout',

      // QR Scanner
      'scan_qr_title': 'Scan QR Code',
      'point_camera': 'Point your camera at the QR code at the parking slot',
      'processing': 'Processing...',
      'select_vehicle': 'Select Vehicle',
      'cancel': 'Cancel',
      'ok': 'OK',
      'gate_opening': '✅ Gate Opening',
      'session_started':
          'Your parking session at {slot} has started.\n\nVehicle: {plate}',
      'invalid_qr':
          'Invalid QR Code ({slot}). Please scan an official OKU slot QR.',
      'already_parked':
          'You already have an active parking session. Please check out first.',
      'slot_occupied': 'Slot {slot} is currently occupied by another vehicle.',
      'no_vehicle_reg': 'Please register a vehicle in your profile first.',
      'not_approved': 'Your OKU registration is still pending admin approval.',
      'account_rejected': 'Your OKU registration was rejected. Contact admin.',
      'retry_camera': 'Retry Camera',

      // Vehicles & History
      'plate_number': 'Plate Number *',
      'car_brand': 'Car Brand (e.g., Proton, Honda)',
      'car_color': 'Car Color',
      'upload_plate': 'Upload Vehicle Plate Photo (Optional)',
      'save_vehicle': 'SAVE VEHICLE',
      'vehicle_added': 'Vehicle added successfully!',
      'enter_plate': 'Please enter a vehicle plate number.',
      'no_vehicles': 'No vehicles registered.',
      'delete_vehicle': 'Delete Vehicle?',
      'delete_vehicle_msg': 'Remove {plate} from your registered vehicles?',
      'delete': 'Delete',
      'parking_history': 'Parking History',
      'no_history': 'No parking history available.',
      'active': 'Active',
      'completed': 'Completed',

      // Security Dashboard
      'security_dashboard': 'Security Dashboard',
      'realtime_monitoring': 'Real-Time Slot Monitoring',
      'occupied': 'Occupied',
      'vacant': 'Vacant',
      'plate_label': 'Plate',
      'guest_manual': 'Guest (Manual)',
      'user_app': 'User App',
      'manual_open': 'Manual Open',
      'manual_entry': 'Manual Entry',
      'enter_guest_details': 'Enter guest vehicle details to open the gate.',
      'open_gate': 'OPEN GATE',
      'verify_plate': 'Verify Registered OKU Vehicle',
      'verify_btn': 'Verify',
      'close': 'Close',
      'checkout_confirm': 'End parking session for {plate} and close the gate?',
    },
    'ms': {
      // Role Selection & Login
      'welcome': 'Selamat Datang!',
      'select_role': 'Sila pilih peranan anda',
      'oku_user': 'Pengguna OKU',
      'oku_user_sub': 'Daftar, imbas QR, letak kenderaan anda',
      'security': 'Anggota Keselamatan',
      'security_sub': 'Pantau petak, urus pelawat, semak nombor plat',
      'admin': 'Pentadbir Sistem',
      'admin_portal': 'Log Masuk Portal Admin',
      'login_as': 'Log Masuk sebagai',
      'enter_credentials': 'Masukkan maklumat log masuk anda',
      'email': 'E-mel',
      'password': 'Kata Laluan',
      'forgot_password': 'Lupa Kata Laluan?',
      'no_account': 'Belum mempunyai akaun?',
      'register_here': 'Daftar Di Sini',
      'enter_both': 'Sila masukkan e-mel dan kata laluan.',
      'enter_email_first': 'Sila masukkan alamat e-mel anda terlebih dahulu.',
      'reset_sent':
          'Jika akaun menggunakan e-mel ini, pautan tetapan semula kata laluan akan dihantar.',
      'reset_sending': 'Sedang menghantar pautan...',
      'reset_user_not_found': 'Tiada akaun didaftarkan dengan e-mel ini.',
      'reset_disabled':
          'Tetapan semula kata laluan tidak diaktifkan untuk projek Firebase ini.',
      'reset_too_many': 'Terlalu banyak permintaan. Sila tunggu dan cuba lagi.',
      'reset_network_error':
          'Ralat rangkaian. Semak sambungan internet dan cuba lagi.',
      'reset_failed':
          'Tidak dapat menghantar e-mel tetapan semula kata laluan. Sila cuba lagi.',

      // Register
      'register_account': 'Daftar Akaun',
      'full_name': 'Nama Penuh *',
      'oku_id': 'No. Kad OKU *',
      'phone': 'Nombor Telefon *',
      'upload_oku_card': 'Muat Naik Gambar Kad OKU *',
      'register_btn': 'DAFTAR',
      'fill_required': 'Sila lengkapkan semua ruangan wajib.',
      'full_name_required': 'Sila masukkan nama penuh anda.',
      'oku_id_required': 'Sila masukkan nombor Kad OKU anda.',
      'oku_id_hint': '2 huruf besar diikuti 12 nombor (cth: LD110112000833).',
      'oku_id_invalid_format':
          'No. Kad OKU mesti mempunyai 2 huruf diikuti 12 nombor.',
      'phone_required': 'Sila masukkan nombor telefon anda.',
      'email_required': 'Sila masukkan alamat e-mel anda.',
      'email_invalid':
          'Sila masukkan alamat e-mel yang sah (cth: nama@contoh.com).',
      'password_required': 'Sila masukkan kata laluan.',
      'password_hint': 'Sekurang-kurangnya 6 aksara.',
      'password_min_length': 'Kata laluan mesti sekurang-kurangnya 6 aksara.',
      'confirm_password': 'Sahkan Kata Laluan *',
      'confirm_password_required': 'Sila sahkan kata laluan anda.',
      'password_mismatch': 'Kata laluan tidak sepadan.',
      'upload_card_req': 'Sila muat naik gambar Kad OKU anda.',
      'reg_success': 'Pendaftaran berjaya! Menunggu pengesahan admin.',

      // User Dashboard
      'dashboard': 'Papan Pemuka',
      'welcome_user': 'Selamat datang',
      'verified': '✅ Disahkan',
      'pending_approval': '⏳ Menunggu Pengesahan',
      'rejected': '❌ Ditolak',
      'parking_at': 'Sedang parkir di',
      'vehicle': 'Kenderaan',
      'check_out': 'DAFTAR KELUAR',
      'checkout_btn': 'Daftar Keluar',
      'checkout_msg':
          'Daftar keluar berjaya! Sila keluar — palang akan ditutup dalam 5 saat.',
      'scan_qr': 'Imbas QR\ndi Petak',
      'my_vehicles': 'Kenderaan Saya',
      'add_vehicle': 'Tambah Kenderaan',
      'history': 'Sejarah Parkir',
      'logout': 'Log Keluar',

      // QR Scanner
      'scan_qr_title': 'Imbas Kod QR',
      'point_camera': 'Halakan kamera anda ke kod QR di petak parkir',
      'processing': 'Sedang diproses...',
      'select_vehicle': 'Pilih Kenderaan',
      'cancel': 'Batal',
      'ok': 'OK',
      'gate_opening': '✅ Palang Dibuka',
      'session_started':
          'Sesi parkir anda di {slot} telah bermula.\n\nKenderaan: {plate}',
      'invalid_qr':
          'Kod QR tidak sah ({slot}). Sila imbas kod QR petak OKU rasmi.',
      'already_parked':
          'Anda sudah mempunyai sesi parkir aktif. Sila daftar keluar dahulu.',
      'slot_occupied': 'Petak {slot} sedang digunakan oleh kenderaan lain.',
      'no_vehicle_reg':
          'Sila daftarkan kenderaan dalam profil anda terlebih dahulu.',
      'not_approved': 'Pendaftaran OKU anda masih menunggu pengesahan admin.',
      'account_rejected': 'Pendaftaran OKU anda ditolak. Sila hubungi admin.',
      'retry_camera': 'Cuba Kamera Semula',

      // Vehicles & History
      'plate_number': 'Nombor Plat *',
      'car_brand': 'Jenama Kereta (cth: Proton, Honda)',
      'car_color': 'Warna Kereta',
      'upload_plate': 'Muat Naik Gambar Plat (Pilihan)',
      'save_vehicle': 'SIMPAN KENDERAAN',
      'vehicle_added': 'Kenderaan berjaya ditambah!',
      'enter_plate': 'Sila masukkan nombor plat kenderaan.',
      'no_vehicles': 'Tiada kenderaan didaftarkan.',
      'delete_vehicle': 'Padam Kenderaan?',
      'delete_vehicle_msg': 'Padam {plate} daripada senarai kenderaan anda?',
      'delete': 'Padam',
      'parking_history': 'Sejarah Parkir',
      'no_history': 'Tiada rekod sejarah parkir.',
      'active': 'Aktif',
      'completed': 'Selesai',

      // Security Dashboard
      'security_dashboard': 'Papan Pemuka Keselamatan',
      'realtime_monitoring': 'Pemantauan Petak Masa Nyata',
      'occupied': 'Berpenghuni',
      'vacant': 'Kosong',
      'plate_label': 'Plat',
      'guest_manual': 'Pelawat (Manual)',
      'user_app': 'Aplikasi Pengguna',
      'manual_open': 'Buka Manual',
      'manual_entry': 'Kemasukan Manual',
      'enter_guest_details':
          'Masukkan butiran kenderaan pelawat untuk membuka palang.',
      'open_gate': 'BUKA PALANG',
      'verify_plate': 'Semak Kenderaan OKU Berdaftar',
      'verify_btn': 'Semak',
      'close': 'Tutup',
      'checkout_confirm':
          'Tamatkan sesi parkir untuk {plate} dan tutup palang?',
    },
  };
}

class LanguageAwareBuilder extends StatefulWidget {
  final WidgetBuilder builder;

  const LanguageAwareBuilder({super.key, required this.builder});

  @override
  State<LanguageAwareBuilder> createState() => _LanguageAwareBuilderState();
}

class _LanguageAwareBuilderState extends State<LanguageAwareBuilder> {
  @override
  void initState() {
    super.initState();
    AppStrings.lang.addListener(_handleLanguageChanged);
  }

  @override
  void dispose() {
    AppStrings.lang.removeListener(_handleLanguageChanged);
    super.dispose();
  }

  void _handleLanguageChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

class LanguageToggleButton extends StatelessWidget {
  final Color textColor;
  const LanguageToggleButton({super.key, this.textColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppStrings.lang,
      builder: (context, currentLang, _) {
        return TextButton.icon(
          onPressed: AppStrings.toggleLanguage,
          icon: Icon(Icons.language, size: 18, color: textColor),
          label: Text(
            currentLang == 'en' ? 'BM' : 'EN',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
