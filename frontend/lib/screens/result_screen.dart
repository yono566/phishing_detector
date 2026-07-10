import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/result_card.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final String url = result['url'] ?? 'Unknown URL';
    final bool isPhishing = result['is_phishing'] ?? false;
    final double confidence = (result['confidence'] ?? 0.0) as double;
    final Map<String, dynamic> features = result['features'] ?? {};

    // Formatting confidence percentage
    final int confidencePercent = (confidence * 100).round();
    
    // UI Theme values based on Phishing classification
    final Color primaryColor = isPhishing ? const Color(0xFFEF4444) : const Color(0xFF10B981); // Red vs Emerald
    final Color glowColor = primaryColor.withOpacity(0.15);
    final IconData statusIcon = isPhishing ? Icons.gpp_bad : Icons.verified_user;
    final String statusTitle = isPhishing ? 'TERDETEKSI PHISHING' : 'TERDETEKSI AMAN (LEGITIMATE)';
    
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF020617),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Custom AppBar Row
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.05),
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Hasil Analisis',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Prediction Banner Card
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.02),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: glowColor,
                          blurRadius: 40,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Status Icon
                        Icon(
                          statusIcon,
                          color: primaryColor,
                          size: 72,
                        ),
                        const SizedBox(height: 16),
                        
                        // Result Text
                        Text(
                          statusTitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            color: primaryColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Confidence level
                        Text(
                          'Tingkat Keyakinan Model XGBoost:',
                          style: GoogleFonts.inter(
                            color: Colors.grey[400],
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$confidencePercent%',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Scanned URL Display
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            url,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: Colors.grey[300],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Recommendations Section
                  Text(
                    'Rekomendasi Keamanan',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isPhishing 
                          ? Colors.redAccent.withOpacity(0.06) 
                          : const Color(0xFF10B981).withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isPhishing 
                            ? Colors.redAccent.withOpacity(0.15) 
                           : const Color(0xFF10B981).withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isPhishing ? Icons.warning_amber_rounded : Icons.gpp_good_outlined,
                          color: primaryColor,
                          size: 24,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            isPhishing
                                ? 'PERINGATAN! Situs web ini menunjukkan ciri-ciri phishing yang kuat. Hindari memasukkan kredensial login, informasi kartu kredit, atau data sensitif lainnya.'
                                : 'Situs web ini tergolong aman berdasarkan struktur URL-nya. Namun, tetap pastikan situs menggunakan HTTPS dan periksa keaslian konten halaman sebelum melanjutkan.',
                            style: GoogleFonts.inter(
                              color: Colors.grey[300],
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Extracted Features Section
                  Text(
                    'Detail Ekstraksi Fitur URL',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Feature lists
                  FeatureRow(
                    label: 'Panjang URL (Karakter)',
                    value: '${features['url_length'] ?? 0}',
                    icon: Icons.text_fields,
                    isSuspicious: (features['url_length'] ?? 0) > 100,
                  ),
                  FeatureRow(
                    label: 'Jumlah Titik (Dots)',
                    value: '${features['num_dots'] ?? 0}',
                    icon: Icons.scatter_plot_outlined,
                    isSuspicious: (features['num_dots'] ?? 0) >= 4,
                  ),
                  FeatureRow(
                    label: 'Jumlah Tanda Hubung (Hyphens)',
                    value: '${features['num_hyphens'] ?? 0}',
                    icon: Icons.remove,
                    isSuspicious: (features['num_hyphens'] ?? 0) >= 3,
                  ),
                  FeatureRow(
                    label: 'Menggunakan IP Address',
                    value: (features['has_ip'] ?? 0) == 1 ? 'Ya (Bahaya)' : 'Tidak',
                    icon: Icons.settings_ethernet,
                    isSuspicious: (features['has_ip'] ?? 0) == 1,
                  ),
                  FeatureRow(
                    label: 'Mengandung Simbol @',
                    value: (features['has_at_symbol'] ?? 0) == 1 ? 'Ya (Bahaya)' : 'Tidak',
                    icon: Icons.alternate_email,
                    isSuspicious: (features['has_at_symbol'] ?? 0) == 1,
                  ),
                  FeatureRow(
                    label: 'Jumlah Subdomain',
                    value: '${features['num_subdomains'] ?? 0}',
                    icon: Icons.lan_outlined,
                    isSuspicious: (features['num_subdomains'] ?? 0) >= 2,
                  ),
                  FeatureRow(
                    label: 'Jumlah Garis Miring (Slashes)',
                    value: '${features['num_slashes'] ?? 0}',
                    icon: Icons.code,
                    isSuspicious: (features['num_slashes'] ?? 0) >= 5,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Return Button
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      foregroundColor: Colors.white,
                      surfaceTintColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.white.withOpacity(0.1)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Pindai URL Lain',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
