import 'package:flutter/material.dart';

/// Lightweight bilingual (EN / ES) string resolver for the UI layer.
abstract final class AppStrings {
  static String t(Locale locale, String key) {
    final map = locale.languageCode == 'es' ? _es : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'auth_tagline': 'Smart Vehicle Financing & Credit Scoring',
    'welcome_back': 'Welcome back',
    'signin_subtitle':
        'Sign in to simulate loans, compare vehicles, and check your credit score.',
    'email_label': 'Email address',
    'email_hint': 'buyer@example.com',
    'password_label': 'Password',
    'password_hint': 'Enter your password',
    'forgot_password': 'Forgot password?',
    'sign_in': 'Sign In',
    'no_account': "Don't have an account?",
    'create_account': 'Create account',
    'register_title': 'Create Buyer Account',
    'register_step_0': 'Step 1 of 3 — Verify your email address',
    'register_step_1': 'Step 2 of 3 — Enter your 6-digit OTP code',
    'register_step_2': 'Step 3 of 3 — Identity (RENIEC) & financial profile',
    'send_code': 'Send Verification Code',
    'verify_code': 'Verify Code',
    'change_email': 'Change email',
    'complete_registration': 'Complete Registration',
    'recover_title': 'Recover Password',
    'recover_step_1': 'Request a reset token via email to regain access.',
    'recover_step_2':
        'Enter the reset token from your email and choose a new password.',
    'send_recovery': 'Send Recovery Email',
    'reset_password': 'Reset Password',
  };

  static const Map<String, String> _es = {
    'auth_tagline': 'Financiamiento Vehicular y Scoring Crediticio',
    'welcome_back': 'Bienvenido de nuevo',
    'signin_subtitle':
        'Inicia sesión para simular créditos, comparar vehículos y ver tu score.',
    'email_label': 'Correo electrónico',
    'email_hint': 'comprador@ejemplo.com',
    'password_label': 'Contraseña',
    'password_hint': 'Ingresa tu contraseña',
    'forgot_password': '¿Olvidaste tu contraseña?',
    'sign_in': 'Iniciar Sesión',
    'no_account': '¿No tienes una cuenta?',
    'create_account': 'Crear cuenta',
    'register_title': 'Crear Cuenta de Comprador',
    'register_step_0': 'Paso 1 de 3 — Verifica tu correo electrónico',
    'register_step_1': 'Paso 2 de 3 — Ingresa tu código OTP de 6 dígitos',
    'register_step_2': 'Paso 3 de 3 — Identidad (RENIEC) y perfil financiero',
    'send_code': 'Enviar Código de Verificación',
    'verify_code': 'Verificar Código',
    'change_email': 'Cambiar correo',
    'complete_registration': 'Completar Registro',
    'recover_title': 'Recuperar Contraseña',
    'recover_step_1': 'Solicita un token de recuperación por correo.',
    'recover_step_2':
        'Ingresa el token recibido y define tu nueva contraseña.',
    'send_recovery': 'Enviar Correo de Recuperación',
    'reset_password': 'Restablecer Contraseña',
  };
}
