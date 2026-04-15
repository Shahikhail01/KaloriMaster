class ApiConstants {
  ApiConstants._();

  // MiniMax LLM — nutrition lookups
  // Global endpoint: api.minimax.io
  static const String minimaxBaseUrl = 'https://api.minimax.io/v1';
  static const String minimaxApiKey =
      'sk-cp-uIHDBUPhYE4x5rr1R3kR1OoEVe5i_cuigLDc-XBhk0FLd4O2sYsru4aor1RmsdVR2Rg_xjdI28ykWr9AtQqTxJqGPul1ELJrIcT5HwUw2JUSXtdIQrjpzs0';
  static const String minimaxModel = 'MiniMax-M2.5';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Google Cloud Vision — OCR for menu scanning
  // Must be an API key, NOT an OAuth Client ID.
  // console.cloud.google.com → Credentials → + Create Credentials → API key
  static const String googleVisionBaseUrl = 'https://vision.googleapis.com/v1';
  static const String googleVisionApiKey =
      'AIzaSyCcbznW3-L8vnLNmZyEtOm5KdhtGpEvqQs';
}
