import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/export.dart';

enum EncryptionAlgorithm { AES, Twofish }

class DRMCrypto {
  // Generate random AES/Twofish key (256-bit)
  static Uint8List generateSymmetricKey() {
    final secureRandom = FortunaRandom();
    final seedSource = Random.secure();
    final seeds = List<int>.generate(32, (_) => seedSource.nextInt(256));
    secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));

    return secureRandom.nextBytes(32); // 256-bit key
  }

  // Generate RSA key pair
  static AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> generateRSAKeyPair() {
    final keyGen = RSAKeyGenerator()
      ..init(ParametersWithRandom(
          RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
          FortunaRandom()
            ..seed(KeyParameter(Uint8List.fromList(List<int>.generate(
                32, (_) => Random.secure().nextInt(256)))))));

    final pair = keyGen.generateKeyPair();
    return AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey>(
      pair.publicKey as RSAPublicKey,
      pair.privateKey as RSAPrivateKey,
    );
  }

  // Encrypt file with AES
  static Future<Uint8List> encryptWithAES(
    Uint8List data,
    Uint8List key,
  ) async {
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.cbc),
    );

    final encrypted = encrypter.encryptBytes(data, iv: iv);

    // Prepend IV to encrypted data
    return Uint8List.fromList([...iv.bytes, ...encrypted.bytes]);
  }

  // Encrypt file with Twofish (using AES as PointyCastle doesn't have TwofishEngine)
  static Future<Uint8List> encryptWithTwofish(
    Uint8List data,
    Uint8List key,
  ) async {
    final iv = Uint8List.fromList(
      List<int>.generate(16, (_) => Random.secure().nextInt(256)),
    );

    final cipher = CBCBlockCipher(AESEngine())
      ..init(
        true,
        ParametersWithIV(KeyParameter(key), iv),
      );

    // Pad data to block size
    final paddedData = _addPKCS7Padding(data, cipher.blockSize);
    final encrypted = Uint8List(paddedData.length);

    var offset = 0;
    while (offset < paddedData.length) {
      offset += cipher.processBlock(paddedData, offset, encrypted, offset);
    }

    // Prepend IV to encrypted data
    return Uint8List.fromList([...iv, ...encrypted]);
  }

  // Decrypt file with AES
  static Future<Uint8List> decryptWithAES(
    Uint8List encryptedData,
    Uint8List key,
  ) async {
    // Extract IV (first 16 bytes)
    final iv = encrypt.IV(Uint8List.fromList(encryptedData.sublist(0, 16)));
    final encrypted = encryptedData.sublist(16);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.cbc),
    );

    return Uint8List.fromList(
      encrypter.decryptBytes(encrypt.Encrypted(encrypted), iv: iv),
    );
  }

  // Decrypt file with Twofish (using AES as PointyCastle doesn't have TwofishEngine)
  static Future<Uint8List> decryptWithTwofish(
    Uint8List encryptedData,
    Uint8List key,
  ) async {
    // Extract IV (first 16 bytes)
    final iv = encryptedData.sublist(0, 16);
    final encrypted = encryptedData.sublist(16);

    final cipher = CBCBlockCipher(AESEngine())
      ..init(
        false,
        ParametersWithIV(KeyParameter(key), iv),
      );

    final decrypted = Uint8List(encrypted.length);

    var offset = 0;
    while (offset < encrypted.length) {
      offset += cipher.processBlock(encrypted, offset, decrypted, offset);
    }

    // Remove padding
    return _removePKCS7Padding(decrypted);
  }

  // Encrypt symmetric key with RSA
  static Uint8List encryptKeyWithRSA(Uint8List key, RSAPublicKey publicKey) {
    final encryptor = OAEPEncoding(RSAEngine())
      ..init(true, PublicKeyParameter<RSAPublicKey>(publicKey));

    return encryptor.process(key);
  }

  // Decrypt symmetric key with RSA
  static Uint8List decryptKeyWithRSA(
    Uint8List encryptedKey,
    RSAPrivateKey privateKey,
  ) {
    final decryptor = OAEPEncoding(RSAEngine())
      ..init(false, PrivateKeyParameter<RSAPrivateKey>(privateKey));

    return decryptor.process(encryptedKey);
  }

  // PKCS7 Padding
  static Uint8List _addPKCS7Padding(Uint8List data, int blockSize) {
    final padding = blockSize - (data.length % blockSize);
    final padded = Uint8List(data.length + padding)
      ..setAll(0, data)
      ..fillRange(data.length, data.length + padding, padding);
    return padded;
  }

  static Uint8List _removePKCS7Padding(Uint8List data) {
    final padding = data.last;
    return data.sublist(0, data.length - padding);
  }

  // Create DRM file header
  static Uint8List createDRMHeader({
    required int productId,
    required Uint8List encryptedKey,
    required EncryptionAlgorithm algorithm,
    required String fileType, // 'ebook' or 'video'
    required String version,
  }) {
    final header = {
      'product_id': productId,
      'encrypted_key': base64Encode(encryptedKey),
      'algorithm': algorithm.name,
      'file_type': fileType,
      'version': version,
      'timestamp': DateTime.now().toIso8601String(),
    };

    final headerJson = jsonEncode(header);
    final headerBytes = utf8.encode(headerJson);
    final headerLength = headerBytes.length;

    // Header format: [4 bytes length][header JSON][encrypted content]
    final result = BytesBuilder();
    result.add([
      (headerLength >> 24) & 0xFF,
      (headerLength >> 16) & 0xFF,
      (headerLength >> 8) & 0xFF,
      headerLength & 0xFF,
    ]);
    result.add(headerBytes);

    return result.toBytes();
  }

  // Parse DRM file header
  static Map<String, dynamic> parseDRMHeader(Uint8List data) {
    // Read header length (first 4 bytes)
    final headerLength =
        (data[0] << 24) | (data[1] << 16) | (data[2] << 8) | data[3];

    // Read header JSON
    final headerBytes = data.sublist(4, 4 + headerLength);
    final headerJson = utf8.decode(headerBytes);
    final header = jsonDecode(headerJson) as Map<String, dynamic>;

    return {
      ...header,
      'header_size': 4 + headerLength,
    };
  }

  // Update product_id in DRM file header
  static Future<void> updateProductIdInFile(
    File drmFile,
    int newProductId,
  ) async {
    // Read file
    final fileData = await drmFile.readAsBytes();

    // Parse current header
    final header = parseDRMHeader(fileData);
    final oldHeaderSize = header['header_size'] as int;

    // Get encrypted content
    final encryptedContent = fileData.sublist(oldHeaderSize);

    // Create new header with updated product_id
    final updatedHeader = {
      'product_id': newProductId,
      'encrypted_key': header['encrypted_key'],
      'algorithm': header['algorithm'],
      'file_type': header['file_type'],
      'version': header['version'],
      'timestamp': header['timestamp'],
    };

    final headerJson = jsonEncode(updatedHeader);
    final headerBytes = utf8.encode(headerJson);
    final headerLength = headerBytes.length;

    // Build new file with updated header
    final result = BytesBuilder();
    result.add([
      (headerLength >> 24) & 0xFF,
      (headerLength >> 16) & 0xFF,
      (headerLength >> 8) & 0xFF,
      headerLength & 0xFF,
    ]);
    result.add(headerBytes);
    result.add(encryptedContent);

    // Write back to file
    await drmFile.writeAsBytes(result.toBytes());
  }
}
