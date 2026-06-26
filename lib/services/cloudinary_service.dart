import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dttoluopm';
  
  static const String uploadPreset = 'circufarm_upload';
  
  static Future<String> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );
      
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ));
      
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        final imageUrl = data['secure_url'] as String;
        print('Upload berhasil: $imageUrl');
        return imageUrl;
      } else {
        print('Upload gagal: ${response.statusCode}');
        print('Response: $responseBody');
        throw Exception('Gagal upload ke Cloudinary: ${response.statusCode}');
      }
    } catch (e) {
      print('Error upload: $e');
      throw Exception('Gagal upload gambar: $e');
    }
  }
  
  static Future<List<String>> uploadMultipleImages(List<File> images) async {
    final List<String> urls = [];
    
    for (var image in images) {
      try {
        final url = await uploadImage(image);
        urls.add(url);
      } catch (e) {
        print('️ Salah satu gambar gagal di-upload: $e');
      }
    }
    
    return urls;
  }
}