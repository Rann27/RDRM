import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:pointycastle/export.dart';
import 'crypto_service.dart';

class DRMService {
  // RSA key pair (in production, server should hold private key)
  static AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey>? _rsaKeyPair;

  static AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> getRSAKeyPair() {
    _rsaKeyPair ??= DRMCrypto.generateRSAKeyPair();
    return _rsaKeyPair!;
  }

  // Encrypt a file and create DRM protected file
  static Future<File> encryptFile({
    required File inputFile,
    required String outputPath,
    required int productId,
    required EncryptionAlgorithm algorithm,
    String version = '1.0',
    Function(double)? onProgress,
  }) async {
    // Determine file type
    final extension = path.extension(inputFile.path).toLowerCase();
    String fileType;
    String outputExtension;

    if (['.epub', '.pdf'].contains(extension)) {
      fileType = 'ebook';
      outputExtension = '.rbook';
    } else if (['.mp4', '.mkv', '.avi', '.mov'].contains(extension)) {
      fileType = 'video';
      outputExtension = '.rvid';
    } else {
      throw Exception('Unsupported file type: $extension');
    }

    onProgress?.call(0.1);

    // Read input file
    final fileData = await inputFile.readAsBytes();
    onProgress?.call(0.2);

    // Generate symmetric key
    final symmetricKey = DRMCrypto.generateSymmetricKey();
    onProgress?.call(0.3);

    // Encrypt file data with chosen algorithm
    Uint8List encryptedData;
    if (algorithm == EncryptionAlgorithm.AES) {
      encryptedData = await DRMCrypto.encryptWithAES(fileData, symmetricKey);
    } else {
      encryptedData =
          await DRMCrypto.encryptWithTwofish(fileData, symmetricKey);
    }
    onProgress?.call(0.6);

    // Encrypt symmetric key with RSA
    final rsaKeyPair = getRSAKeyPair();
    final encryptedKey = DRMCrypto.encryptKeyWithRSA(
      symmetricKey,
      rsaKeyPair.publicKey,
    );
    onProgress?.call(0.7);

    // Create DRM header
    final header = DRMCrypto.createDRMHeader(
      productId: productId,
      encryptedKey: encryptedKey,
      algorithm: algorithm,
      fileType: fileType,
      version: version,
    );
    onProgress?.call(0.8);

    // Combine header + encrypted data
    final outputData = BytesBuilder();
    outputData.add(header);
    outputData.add(encryptedData);

    // Write to output file
    final outputFileName =
        path.basenameWithoutExtension(inputFile.path) + outputExtension;
    final outputFile = File(path.join(outputPath, outputFileName));
    await outputFile.writeAsBytes(outputData.toBytes());
    onProgress?.call(1.0);

    return outputFile;
  }

  // Decrypt a DRM protected file
  static Future<Uint8List> decryptFile({
    required File drmFile,
    required Uint8List decryptionKey,
    Function(double)? onProgress,
  }) async {
    onProgress?.call(0.1);

    // Read DRM file
    final drmData = await drmFile.readAsBytes();
    onProgress?.call(0.2);

    // Parse header
    final header = DRMCrypto.parseDRMHeader(drmData);
    final headerSize = header['header_size'] as int;
    final algorithm = EncryptionAlgorithm.values.firstWhere(
      (e) => e.name == header['algorithm'],
    );
    onProgress?.call(0.3);

    // Extract encrypted data
    final encryptedData = drmData.sublist(headerSize);
    onProgress?.call(0.4);

    // Decrypt file data
    Uint8List decryptedData;
    if (algorithm == EncryptionAlgorithm.AES) {
      decryptedData = await DRMCrypto.decryptWithAES(
        encryptedData,
        decryptionKey,
      );
    } else {
      decryptedData = await DRMCrypto.decryptWithTwofish(
        encryptedData,
        decryptionKey,
      );
    }
    onProgress?.call(1.0);

    return decryptedData;
  }

  // Read DRM file info without decrypting
  static Future<Map<String, dynamic>> getDRMFileInfo(File drmFile) async {
    final drmData = await drmFile.readAsBytes();
    final header = DRMCrypto.parseDRMHeader(drmData);

    return {
      'product_id': header['product_id'],
      'algorithm': header['algorithm'],
      'file_type': header['file_type'],
      'version': header['version'],
      'timestamp': header['timestamp'],
      'file_size': drmFile.lengthSync(),
    };
  }

  // Export RSA public key (for sharing with server)
  static String exportPublicKey(RSAPublicKey publicKey) {
    return jsonEncode({
      'modulus': publicKey.modulus.toString(),
      'exponent': publicKey.exponent.toString(),
    });
  }

  // Export RSA private key (should be kept secure on server)
  static String exportPrivateKey(RSAPrivateKey privateKey) {
    return jsonEncode({
      'modulus': privateKey.modulus.toString(),
      'exponent': privateKey.exponent.toString(),
      'd': privateKey.d.toString(),
      'p': privateKey.p.toString(),
      'q': privateKey.q.toString(),
    });
  }
}
