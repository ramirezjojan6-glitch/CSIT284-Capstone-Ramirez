import 'package:flutter/material.dart';

const clinicMaroon = Color(0xFF6D3037);
const clinicOrange = Color(0xFFB88A4D);
const clinicCream = Color(0xFFF5F3EE);
const clinicGreen = Color(0xFF3D755D);
const clinicAmber = Color(0xFF966126);
const clinicInk = Color(0xFF292725);
const clinicMuted = Color(0xFF706B65);
const clinicBorder = Color(0xFFE4DFD7);
const clinicSoftRose = Color(0xFFF3E9E7);
const clinicSurface = Color(0xFFFFFFFF);

final clinicTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary: clinicMaroon,
    onPrimary: Colors.white,
    secondary: clinicOrange,
    onSecondary: clinicInk,
    error: Color(0xFFAD3D36),
    onError: Colors.white,
    surface: clinicSurface,
    onSurface: clinicInk,
  ),
  scaffoldBackgroundColor: clinicCream,
  textTheme: ThemeData.light().textTheme.apply(
    bodyColor: clinicInk,
    displayColor: clinicInk,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: clinicSurface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    hintStyle: const TextStyle(color: clinicMuted),
    labelStyle: const TextStyle(color: clinicMuted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: clinicBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: clinicBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: clinicMaroon, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: clinicMaroon,
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: clinicMaroon,
      side: const BorderSide(color: clinicBorder),
      minimumSize: const Size(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  ),
  cardTheme: CardThemeData(
    color: clinicSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: clinicBorder),
      borderRadius: BorderRadius.circular(10),
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: clinicSurface,
    indicatorColor: clinicSoftRose,
    elevation: 0,
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: clinicInk,
    contentTextStyle: TextStyle(color: Colors.white),
  ),
);

class ClinicBackground extends StatelessWidget {
  const ClinicBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: 0.2,
          child: const Image(
            image: AssetImage('assets/clinic.webp'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        ColoredBox(color: clinicMaroon.withValues(alpha: 0.10)),
      ],
    );
  }
}

class ClinicAuthInput extends StatelessWidget {
  const ClinicAuthInput({
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.fieldKey,
    super.key,
  });

  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextEditingController? controller;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      cursorColor: clinicMaroon,
      style: const TextStyle(color: clinicInk, fontSize: 14),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixIconColor: clinicMuted,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 44,
          maxWidth: 48,
          minHeight: 40,
          maxHeight: 44,
        ),
      ),
    );
  }
}

class ClinicAuthButton extends StatelessWidget {
  const ClinicAuthButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(label),
      ),
    );
  }
}
