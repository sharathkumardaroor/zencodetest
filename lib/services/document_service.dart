import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/document.dart';

class DocumentService {
  static const String _documentsKey = 'documents';
  static const String _vaultFolderName = 'DocumentVault';

  // Get the vault directory
  Future<Directory> getVaultDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory('${appDir.path}/$_vaultFolderName');
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }
    return vaultDir;
  }

  // Save documents list to SharedPreferences
  Future<void> _saveDocuments(List<Document> documents) async {
    final prefs = await SharedPreferences.getInstance();
    final documentsJson = documents.map((doc) => doc.toJson()).toList();
    await prefs.setString(_documentsKey, jsonEncode(documentsJson));
  }

  // Load documents list from SharedPreferences
  Future<List<Document>> loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final documentsString = prefs.getString(_documentsKey);
    
    if (documentsString == null) return [];
    
    final documentsJson = jsonDecode(documentsString) as List;
    return documentsJson.map((json) => Document.fromJson(json)).toList();
  }

  // Add a new document to the vault from file picker
  Future<Document?> addDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        return await _saveFileToVault(file, result.files.single.name);
      }
    } catch (e) {
      debugPrint('Error adding document: $e');
    }
    return null;
  }

  // Take a photo and add to vault
  Future<Document?> takePhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        return await _saveFileToVault(file, fileName);
      }
    } catch (e) {
      debugPrint('Error taking photo: $e');
    }
    return null;
  }

  // Pick image from gallery
  Future<Document?> pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final fileName = image.name;
        return await _saveFileToVault(file, fileName);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
    return null;
  }

  // Helper method to save file to vault
  Future<Document?> _saveFileToVault(File file, String originalFileName) async {
    try {
      final vaultDir = await getVaultDirectory();
      
      // Generate unique filename if file already exists
      String fileName = originalFileName;
      String baseName = fileName.split('.').first;
      String extension = fileName.contains('.') ? '.${fileName.split('.').last}' : '';
      int counter = 1;
      
      while (await File('${vaultDir.path}/$fileName').exists()) {
        fileName = '${baseName}_$counter$extension';
        counter++;
      }
      
      final newPath = '${vaultDir.path}/$fileName';
      await file.copy(newPath);
      
      final document = Document(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: fileName,
        path: newPath,
        type: extension.replaceFirst('.', '').toUpperCase(),
        size: await file.length(),
        dateAdded: DateTime.now(),
        dateModified: await file.lastModified(),
      );

      final documents = await loadDocuments();
      documents.add(document);
      await _saveDocuments(documents);
      
      return document;
    } catch (e) {
      debugPrint('Error saving file to vault: $e');
      return null;
    }
  }

  // Delete a document
  Future<bool> deleteDocument(Document document) async {
    try {
      final file = File(document.path);
      if (await file.exists()) {
        await file.delete();
      }
      
      final documents = await loadDocuments();
      documents.removeWhere((doc) => doc.id == document.id);
      await _saveDocuments(documents);
      
      return true;
    } catch (e) {
      debugPrint('Error deleting document: $e');
      return false;
    }
  }

  // Update document (for favorites, tags, description)
  Future<bool> updateDocument(Document updatedDocument) async {
    try {
      final documents = await loadDocuments();
      final index = documents.indexWhere((doc) => doc.id == updatedDocument.id);
      
      if (index != -1) {
        documents[index] = updatedDocument;
        await _saveDocuments(documents);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating document: $e');
      return false;
    }
  }

  // Rename document file and update metadata
  Future<bool> renameDocument(Document document, String newName) async {
    try {
      final oldFile = File(document.path);
      if (!await oldFile.exists()) {
        debugPrint('Original file does not exist: ${document.path}');
        return false;
      }

      // Extract extension from original file
      final extension = document.path.split('.').last;
      
      // Ensure new name has the correct extension
      String finalNewName = newName;
      if (!newName.toLowerCase().endsWith('.${extension.toLowerCase()}')) {
        finalNewName = '$newName.$extension';
      }

      // Create new file path
      final vaultDir = await getVaultDirectory();
      String newPath = '${vaultDir.path}/$finalNewName';
      
      // Check if new filename already exists and generate unique name if needed
      int counter = 1;
      String baseName = finalNewName.split('.').first;
      while (await File(newPath).exists()) {
        finalNewName = '${baseName}_$counter.$extension';
        newPath = '${vaultDir.path}/$finalNewName';
        counter++;
      }

      // Rename the physical file
      await oldFile.rename(newPath);
      
      // Update document metadata
      final updatedDocument = document.copyWith(
        name: finalNewName,
        path: newPath,
        dateModified: DateTime.now(),
      );

      // Update in documents list
      final documents = await loadDocuments();
      final index = documents.indexWhere((doc) => doc.id == document.id);
      
      if (index != -1) {
        documents[index] = updatedDocument;
        await _saveDocuments(documents);
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('Error renaming document: $e');
      return false;
    }
  }

  // Search documents
  Future<List<Document>> searchDocuments(String query) async {
    final documents = await loadDocuments();
    if (query.isEmpty) return documents;
    
    return documents.where((doc) {
      return doc.name.toLowerCase().contains(query.toLowerCase()) ||
             doc.type.toLowerCase().contains(query.toLowerCase()) ||
             doc.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())) ||
             (doc.description?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  // Get documents by type
  Future<List<Document>> getDocumentsByType(String type) async {
    final documents = await loadDocuments();
    return documents.where((doc) => doc.type.toLowerCase() == type.toLowerCase()).toList();
  }

  // Get favorite documents
  Future<List<Document>> getFavoriteDocuments() async {
    final documents = await loadDocuments();
    return documents.where((doc) => doc.isFavorite).toList();
  }

  // Get recent documents (last 30 days)
  Future<List<Document>> getRecentDocuments() async {
    final documents = await loadDocuments();
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return documents.where((doc) => doc.dateAdded.isAfter(thirtyDaysAgo)).toList();
  }

  // Get vault statistics
  Future<Map<String, dynamic>> getVaultStats() async {
    final documents = await loadDocuments();
    final totalSize = documents.fold<int>(0, (sum, doc) => sum + doc.size);
    
    final typeCount = <String, int>{};
    for (final doc in documents) {
      typeCount[doc.type] = (typeCount[doc.type] ?? 0) + 1;
    }
    
    return {
      'totalDocuments': documents.length,
      'totalSize': totalSize,
      'favoriteCount': documents.where((doc) => doc.isFavorite).length,
      'typeBreakdown': typeCount,
    };
  }
}