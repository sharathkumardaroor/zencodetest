import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import '../models/document.dart';
import '../services/document_service.dart';
import '../utils/file_utils.dart';

class DocumentDetailScreen extends StatefulWidget {
  final Document document;
  final VoidCallback onUpdate;

  const DocumentDetailScreen({
    super.key,
    required this.document,
    required this.onUpdate,
  });

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  final DocumentService _documentService = DocumentService();
  late Document _document;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _document = widget.document;
    _descriptionController.text = _document.description ?? '';
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _openFile() async {
    try {
      final result = await OpenFile.open(_document.path);
      if (result.type != ResultType.done) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Cannot open file: ${result.message}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening file: $e')),
        );
      }
    }
  }

  Future<void> _toggleFavorite() async {
    final updatedDocument = _document.copyWith(isFavorite: !_document.isFavorite);
    final success = await _documentService.updateDocument(updatedDocument);
    if (success) {
      setState(() {
        _document = updatedDocument;
      });
      widget.onUpdate();
    }
  }

  Future<void> _saveChanges() async {
    final updatedDocument = _document.copyWith(
      description: _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
    );
    
    final success = await _documentService.updateDocument(updatedDocument);
    if (success) {
      setState(() {
        _document = updatedDocument;
        _isEditing = false;
      });
      widget.onUpdate();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document updated successfully!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update document')),
        );
      }
    }
  }

  Future<void> _addTag() async {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_document.tags.contains(tag)) {
      final updatedTags = [..._document.tags, tag];
      final updatedDocument = _document.copyWith(tags: updatedTags);
      
      final success = await _documentService.updateDocument(updatedDocument);
      if (success) {
        setState(() {
          _document = updatedDocument;
        });
        _tagController.clear();
        widget.onUpdate();
      }
    }
  }

  Future<void> _removeTag(String tag) async {
    final updatedTags = _document.tags.where((t) => t != tag).toList();
    final updatedDocument = _document.copyWith(tags: updatedTags);
    
    final success = await _documentService.updateDocument(updatedDocument);
    if (success) {
      setState(() {
        _document = updatedDocument;
      });
      widget.onUpdate();
    }
  }

  Future<void> _renameDocument() async {
    final currentName = _document.name;
    final nameWithoutExtension = currentName.contains('.') 
        ? currentName.substring(0, currentName.lastIndexOf('.'))
        : currentName;
    
    final TextEditingController renameController = TextEditingController(text: nameWithoutExtension);
    
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: renameController,
              decoration: const InputDecoration(
                labelText: 'New name',
                hintText: 'Enter new document name',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  Navigator.pop(context, value.trim());
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Extension will be preserved automatically',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final name = renameController.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context, name);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && newName != nameWithoutExtension) {
      final success = await _documentService.renameDocument(_document, newName);
      if (success) {
        // Reload the document to get updated information
        final documents = await _documentService.loadDocuments();
        final updatedDoc = documents.firstWhere((doc) => doc.id == _document.id);
        
        setState(() {
          _document = updatedDoc;
        });
        
        widget.onUpdate();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document renamed successfully!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to rename document')),
          );
        }
      }
    }
    
    renameController.dispose();
  }

  Future<void> _deleteDocument() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete "${_document.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _documentService.deleteDocument(_document);
      if (success) {
        widget.onUpdate();
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document deleted successfully!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete document')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fileIcon = FileUtils.getFileIcon(_document.fileExtension);
    final fileColor = FileUtils.getFileColor(_document.fileExtension);
    final dateFormat = DateFormat('MMM dd, yyyy \'at\' HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_document.name),
        actions: [
          IconButton(
            icon: Icon(
              _document.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _document.isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  setState(() => _isEditing = !_isEditing);
                  break;
                case 'rename':
                  _renameDocument();
                  break;
                case 'delete':
                  _deleteDocument();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(_isEditing ? Icons.close : Icons.edit, size: 18),
                    const SizedBox(width: 8),
                    Text(_isEditing ? 'Cancel Edit' : 'Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.drive_file_rename_outline, size: 18),
                    SizedBox(width: 8),
                    Text('Rename'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File Icon and Basic Info
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: fileColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      fileIcon,
                      color: fileColor,
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _document.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: fileColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      FileUtils.getFileTypeDescription(_document.fileExtension),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: fileColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openFile,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open File'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // File Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'File Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow('Size', _document.formattedSize),
                    _buildDetailRow('Type', _document.type.toUpperCase()),
                    _buildDetailRow('Added', dateFormat.format(_document.dateAdded)),
                    _buildDetailRow('Modified', dateFormat.format(_document.dateModified)),
                    _buildDetailRow('Path', _document.path),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Description',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        if (_isEditing)
                          TextButton(
                            onPressed: _saveChanges,
                            child: const Text('Save'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isEditing)
                      TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Add a description...',
                          border: OutlineInputBorder(),
                        ),
                      )
                    else
                      Text(
                        _document.description?.isNotEmpty == true
                            ? _document.description!
                            : 'No description available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _document.description?.isNotEmpty == true
                              ? null
                              : Theme.of(context).colorScheme.outline,
                          fontStyle: _document.description?.isNotEmpty == true
                              ? null
                              : FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tags
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tags',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_document.tags.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _document.tags.map((tag) {
                          return Chip(
                            label: Text(tag),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => _removeTag(tag),
                          );
                        }).toList(),
                      )
                    else
                      Text(
                        'No tags added',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _tagController,
                            decoration: const InputDecoration(
                              hintText: 'Add a tag...',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _addTag(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addTag,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}