import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DocumentUploadPage extends StatefulWidget {
  const DocumentUploadPage({super.key});

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  bool _loading = false;
  String? _filename;
  String? _text;
  String? _error;

  String get _apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  Future<void> _pickAndExtract() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      final request =
          http.MultipartRequest(
              'POST',
              Uri.parse('$_apiBaseUrl/api/v1/documents/extract'),
            )
            ..files.add(
              http.MultipartFile.fromBytes('file', bytes, filename: file.name),
            );
      final response = await request.send();
      final body = await response.stream.bytesToString();
      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }
      final data = jsonDecode(body) as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          _filename = data['filename'] as String?;
          _text = data['text'] as String?;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _useForProfile() async {
    if (_text == null || _text!.isEmpty) return;
    setState(() => _loading = true);
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/documents/parse-profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': _text}),
      );
      if (response.statusCode != 200) {
        throw Exception('No se pudo interpretar el CV');
      }
      if (mounted) Navigator.of(context).pop(jsonDecode(response.body));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cargar CV')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Selecciona un CV en formato PDF o DOCX para extraer su texto.',
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _loading ? null : _pickAndExtract,
            icon: const Icon(Icons.upload_file),
            label: Text(_loading ? 'Procesando...' : 'Seleccionar documento'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_text != null) ...[
            const SizedBox(height: 24),
            Text(
              _filename ?? 'Documento',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SelectableText(_text!.isEmpty ? 'No se encontró texto.' : _text!),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _useForProfile,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Usar datos para llenar mi perfil'),
            ),
          ],
        ],
      ),
    );
  }
}
