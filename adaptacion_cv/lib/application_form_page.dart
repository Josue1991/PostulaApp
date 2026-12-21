import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

class ApplicationFormPage extends StatefulWidget {
  const ApplicationFormPage({super.key});

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _company = TextEditingController();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _sourceUrl = TextEditingController();
  final _notes = TextEditingController();
  String _language = 'es';
  String _applicationStatus = 'Aplicada';
  bool _loading = false;
  String _message = '';

  String get _apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _message = 'Guardando postulación...';
    });
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/applications'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'company': _company.text.trim(),
          'title': _title.text.trim(),
          'description': _description.text.trim(),
          'source_url': _sourceUrl.text.trim().isEmpty
              ? null
              : _sourceUrl.text.trim(),
          'status': _applicationStatus,
          'language': _language,
          'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        }),
      );
      if (!mounted) return;
      if (response.statusCode == 201) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _message = 'Error al guardar (${response.statusCode})');
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'No se pudo conectar con la API');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _extractFromLink() async {
    final url = _sourceUrl.text.trim();
    if (url.isEmpty) {
      setState(() => _message = 'Pega primero el enlace de la vacante');
      return;
    }
    setState(() {
      _loading = true;
      _message = 'Extrayendo información del enlace...';
    });
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/jobs/extract-link'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'url': url}),
      );
      if (response.statusCode != 200) {
        throw Exception(
          'No se pudo extraer la vacante (${response.statusCode})',
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _company.text = data['company'] as String? ?? _company.text;
        _title.text = data['title'] as String? ?? _title.text;
        _description.text = data['description'] as String? ?? _description.text;
        _message = 'Datos extraídos; revísalos antes de registrar';
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _message = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _extractFromImage() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final file = files.first;
    setState(() {
      _loading = true;
      _message = 'Procesando imagen con OCR...';
    });
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_apiBaseUrl/api/v1/documents/extract-image'),
      );
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          await file.readAsBytes(),
          filename: file.name,
        ),
      );
      final uploadResponse = await request.send();
      final uploadBody = await uploadResponse.stream.bytesToString();
      if (uploadResponse.statusCode != 200) {
        throw Exception('OCR no disponible (${uploadResponse.statusCode})');
      }
      final extracted = jsonDecode(uploadBody) as Map<String, dynamic>;
      final textResponse = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/jobs/extract-text'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': extracted['text'] ?? ''}),
      );
      if (textResponse.statusCode != 200) {
        throw Exception('No se pudo interpretar el texto de la imagen');
      }
      final data = jsonDecode(textResponse.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _company.text = data['company'] as String? ?? _company.text;
        _title.text = data['title'] as String? ?? _title.text;
        _description.text = data['description'] as String? ?? _description.text;
        _message = 'Imagen procesada; revisa los datos antes de registrar';
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _message = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: required
          ? (value) =>
                value == null || value.trim().isEmpty ? 'Campo requerido' : null
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva postulación')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _field(_company, 'Empresa', required: true),
            const SizedBox(height: 12),
            _field(_title, 'Cargo', required: true),
            const SizedBox(height: 12),
            _field(
              _description,
              'Descripción de la vacante',
              required: true,
              maxLines: 6,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: const InputDecoration(
                labelText: 'Idioma de los documentos',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'es', child: Text('Español — CV')),
                DropdownMenuItem(value: 'en', child: Text('English — Resume')),
              ],
              onChanged: (value) => setState(() => _language = value ?? 'es'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _applicationStatus,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Aplicada', child: Text('Aplicada')),
                DropdownMenuItem(value: 'Pendiente', child: Text('Pendiente')),
              ],
              onChanged: (value) =>
                  setState(() => _applicationStatus = value ?? 'Aplicada'),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _field(_sourceUrl, 'URL de la vacante')),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Extraer datos del enlace',
                  onPressed: _loading ? null : _extractFromLink,
                  icon: const Icon(Icons.auto_awesome),
                ),
                IconButton(
                  tooltip: 'Extraer datos de una imagen',
                  onPressed: _loading ? null : _extractFromImage,
                  icon: const Icon(Icons.image_search_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _field(_notes, 'Observaciones (opcional)', maxLines: 3),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_loading ? 'Guardando...' : 'Registrar postulación'),
            ),
            const SizedBox(height: 12),
            Text(_message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _company.dispose();
    _title.dispose();
    _description.dispose();
    _sourceUrl.dispose();
    _notes.dispose();
    super.dispose();
  }
}
