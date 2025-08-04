import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FileUtils {
  static IconData getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return FontAwesomeIcons.filePdf;
      case 'doc':
      case 'docx':
        return FontAwesomeIcons.fileWord;
      case 'xls':
      case 'xlsx':
        return FontAwesomeIcons.fileExcel;
      case 'ppt':
      case 'pptx':
        return FontAwesomeIcons.filePowerpoint;
      case 'txt':
        return FontAwesomeIcons.fileLines;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return FontAwesomeIcons.fileImage;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'wmv':
      case 'flv':
        return FontAwesomeIcons.fileVideo;
      case 'mp3':
      case 'wav':
      case 'flac':
      case 'aac':
        return FontAwesomeIcons.fileAudio;
      case 'zip':
      case 'rar':
      case '7z':
      case 'tar':
        return FontAwesomeIcons.fileZipper;
      case 'html':
      case 'htm':
      case 'css':
      case 'js':
      case 'json':
      case 'xml':
        return FontAwesomeIcons.fileCode;
      default:
        return FontAwesomeIcons.file;
    }
  }

  static Color getFileColor(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'ppt':
      case 'pptx':
        return Colors.orange;
      case 'txt':
        return Colors.grey;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.purple;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'wmv':
      case 'flv':
        return Colors.indigo;
      case 'mp3':
      case 'wav':
      case 'flac':
      case 'aac':
        return Colors.teal;
      case 'zip':
      case 'rar':
      case '7z':
      case 'tar':
        return Colors.brown;
      case 'html':
      case 'htm':
      case 'css':
      case 'js':
      case 'json':
      case 'xml':
        return Colors.deepOrange;
      default:
        return Colors.blueGrey;
    }
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  static String getFileTypeDescription(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'PDF Document';
      case 'doc':
      case 'docx':
        return 'Word Document';
      case 'xls':
      case 'xlsx':
        return 'Excel Spreadsheet';
      case 'ppt':
      case 'pptx':
        return 'PowerPoint Presentation';
      case 'txt':
        return 'Text Document';
      case 'jpg':
      case 'jpeg':
        return 'JPEG Image';
      case 'png':
        return 'PNG Image';
      case 'gif':
        return 'GIF Image';
      case 'bmp':
        return 'Bitmap Image';
      case 'webp':
        return 'WebP Image';
      case 'mp4':
        return 'MP4 Video';
      case 'avi':
        return 'AVI Video';
      case 'mov':
        return 'QuickTime Video';
      case 'wmv':
        return 'Windows Media Video';
      case 'flv':
        return 'Flash Video';
      case 'mp3':
        return 'MP3 Audio';
      case 'wav':
        return 'WAV Audio';
      case 'flac':
        return 'FLAC Audio';
      case 'aac':
        return 'AAC Audio';
      case 'zip':
        return 'ZIP Archive';
      case 'rar':
        return 'RAR Archive';
      case '7z':
        return '7-Zip Archive';
      case 'tar':
        return 'TAR Archive';
      case 'html':
      case 'htm':
        return 'HTML Document';
      case 'css':
        return 'CSS Stylesheet';
      case 'js':
        return 'JavaScript File';
      case 'json':
        return 'JSON File';
      case 'xml':
        return 'XML Document';
      default:
        return '${extension.toUpperCase()} File';
    }
  }

  static bool isImageFile(String extension) {
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    return imageExtensions.contains(extension.toLowerCase());
  }

  static bool isVideoFile(String extension) {
    const videoExtensions = ['mp4', 'avi', 'mov', 'wmv', 'flv', 'mkv'];
    return videoExtensions.contains(extension.toLowerCase());
  }

  static bool isAudioFile(String extension) {
    const audioExtensions = ['mp3', 'wav', 'flac', 'aac', 'm4a'];
    return audioExtensions.contains(extension.toLowerCase());
  }

  static bool isPdfFile(String extension) {
    return extension.toLowerCase() == 'pdf';
  }
}