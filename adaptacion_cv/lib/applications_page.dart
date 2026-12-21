import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:excel/excel.dart';

import 'csv_download.dart';
import 'application_form_page.dart';
import 'tailored_resume_page.dart';
import 'drive_authorize.dart';

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  static const _applicationStatuses = [
    'Pendiente',
    'Aplicada',
    'En revisión',
    'Entrevista',
    'Rechazada',
    'Oferta recibida',
    'Cerrada',
  ];
  final _statuses = const [
    'Todos',
    'Pendiente',
    'Aplicada',
    'En revisión',
    'Entrevista',
    'Rechazada',
    'Oferta recibida',
    'Cerrada',
  ];
  List<Map<String, dynamic>> _applications = [];
  String _selectedStatus = 'Todos';
  String _status = 'Cargando postulaciones...';
  bool _loading = true;

  String get _apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    setState(() {
      _loading = true;
      _status = 'Cargando postulaciones...';
    });
    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/api/v1/applications'),
      );
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = jsonDecode(response.body) as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _applications = data.cast<Map<String, dynamic>>();
        _status = _applications.isEmpty
            ? 'Todavía no hay postulaciones registradas'
            : '${_applications.length} postulaciones registradas';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = 'No se pudo cargar el historial';
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredApplications {
    if (_selectedStatus == 'Todos') return _applications;
    return _applications
        .where((application) => application['status'] == _selectedStatus)
        .toList();
  }

  String _csvValue(Object? value) {
    final text = value?.toString() ?? '';
    return '"${text.replaceAll('"', '""')}"';
  }

  Future<void> _exportCsv() async {
    final rows = <List<Object?>>[
      [
        'Fecha de aplicación',
        'Empresa',
        'Cargo',
        'Estado',
        'Idioma',
        'URL',
        'CV generado',
        'Resume generado',
        'Cover letter',
        'Observaciones',
      ],
      ..._filteredApplications.map(
        (application) => [
          application['applied_at'],
          application['company'],
          application['title'],
          application['status'],
          application['language'] == 'en' ? 'English' : 'Español',
          application['source_url'],
          application['cv_document'],
          application['resume_document'],
          application['cover_letter_document'],
          application['notes'],
        ],
      ),
    ];
    final csv = rows.map((row) => row.map(_csvValue).join(',')).join('\r\n');
    await downloadCsv('historial_postulaciones.csv', csv);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte exportado para Excel')),
      );
    }
  }

  Future<void> _downloadDocument(
    Map<String, dynamic> application,
    String format,
  ) async {
    final id = application['id'];
    if (id == null) return;
    final response = await http.get(
      Uri.parse('$_apiBaseUrl/api/v1/applications/$id/export/$format'),
    );
    if (response.statusCode != 200) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo generar el archivo ${format.toUpperCase()}',
            ),
          ),
        );
      }
      return;
    }
    final mimeType = format == 'pdf'
        ? 'application/pdf'
        : 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    await downloadFile('cv_$id.$format', response.bodyBytes, mimeType);
  }

  Future<void> _updateApplicationStatus(
    Map<String, dynamic> application,
    String status,
  ) async {
    final id = application['id'];
    if (id == null) return;
    final response = await http.patch(
      Uri.parse(
        '$_apiBaseUrl/api/v1/applications/$id/status'
        '?status=${Uri.encodeQueryComponent(status)}',
      ),
    );
    if (response.statusCode == 200) {
      await _loadApplications();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el estado')),
      );
    }
  }

  Future<void> _showVersions(Map<String, dynamic> application) async {
    final versions = application['generated_versions'] as List<dynamic>? ?? [];
    final selected = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Versiones del CV'),
        content: SizedBox(
          width: 420,
          child: versions.isEmpty
              ? const Text('No hay versiones guardadas.')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: versions.length,
                  itemBuilder: (_, index) {
                    final version = versions[index] as Map<String, dynamic>;
                    return ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text('Versión ${index + 1}'),
                      subtitle: Text(version['generated_at']?.toString() ?? ''),
                      onTap: () {
                        final draft = version['draft'];
                        if (draft is Map<String, dynamic>) {
                          Navigator.of(dialogContext).pop(draft);
                        }
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
    if (selected != null && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TailoredResumePage(
            job: application,
            initialDraft: selected,
          ),
        ),
      );
    }
  }

  Future<void> _uploadToDrive(Map<String, dynamic> application) async {
    final id = application['id'];
    if (id == null) return;
    try {
      final pdfResponse = await http.get(
        Uri.parse('$_apiBaseUrl/api/v1/applications/$id/export/pdf'),
      );
      final docxResponse = await http.get(
        Uri.parse('$_apiBaseUrl/api/v1/applications/$id/export/docx'),
      );
      if (pdfResponse.statusCode != 200 || docxResponse.statusCode != 200) {
        throw Exception('Primero aprueba un CV generado');
      }
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/integrations/google-drive/upload'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'application_id': id,
          'files': [
            {
              'filename': 'cv_$id.pdf',
              'mime_type': 'application/pdf',
              'content_base64': base64Encode(pdfResponse.bodyBytes),
            },
            {
              'filename': 'cv_$id.docx',
              'mime_type':
                  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
              'content_base64': base64Encode(docxResponse.bodyBytes),
            },
          ],
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Autoriza Google Drive antes de subir archivos');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV guardado en Google Drive')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  void _exportXlsx() {
    final workbook = Excel.createExcel();
    final sheet = workbook['Sheet1'];
    final headers = [
      'Fecha de aplicación',
      'Empresa',
      'Cargo',
      'Estado',
      'Idioma',
      'URL',
      'CV generado',
      'Resume generado',
      'Cover letter',
      'Observaciones',
    ];

    void writeCell(int row, int column, Object? value) {
      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row),
        TextCellValue(value?.toString() ?? ''),
      );
    }

    for (var column = 0; column < headers.length; column++) {
      writeCell(0, column, headers[column]);
    }
    for (var row = 0; row < _filteredApplications.length; row++) {
      final application = _filteredApplications[row];
      final values = [
        application['applied_at'],
        application['company'],
        application['title'],
        application['status'],
        application['language'] == 'en' ? 'English' : 'Español',
        application['source_url'],
        application['cv_document'],
        application['resume_document'],
        application['cover_letter_document'],
        application['notes'],
      ];
      for (var column = 0; column < values.length; column++) {
        writeCell(row + 1, column, values[column]);
      }
    }
    workbook.save(fileName: 'historial_postulaciones.xlsx');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Archivo Excel descargado')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de postulaciones'),
        actions: [
          IconButton(
            tooltip: 'Conectar Google Drive',
            onPressed: () => openDriveAuthorization(
              'http://localhost:8000/api/v1/integrations/google-drive/authorize',
            ),
            icon: const Icon(Icons.cloud_upload_outlined),
          ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _loading ? null : _loadApplications,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Exportar para Excel',
            onPressed: _loading || _filteredApplications.isEmpty
                ? null
                : _exportXlsx,
            icon: const Icon(Icons.table_view_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const ApplicationFormPage()),
          );
          if (created == true && mounted) _loadApplications();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva postulación'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadApplications,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por estado',
                      border: OutlineInputBorder(),
                    ),
                    items: _statuses
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedStatus = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(_status, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  if (_filteredApplications.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No hay postulaciones para este filtro.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ..._filteredApplications.map(_applicationCard),
                ],
              ),
            ),
    );
  }

  Widget _applicationCard(Map<String, dynamic> application) {
    final date = application['applied_at']?.toString() ?? 'Sin fecha';
    final language = application['language'] == 'en' ? 'English' : 'Español';
    final versions = application['generated_versions'] as List<dynamic>? ?? [];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          '${application['title'] ?? 'Sin cargo'} — ${application['company'] ?? 'Sin empresa'}',
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Estado: ${application['status'] ?? 'Pendiente'}\n'
            'Idioma: $language\n'
            'Fecha: $date\n'
            'Versiones generadas: ${versions.length}',
          ),
        ),
        isThreeLine: true,
        leading: const CircleAvatar(child: Icon(Icons.work_outline)),
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones del CV',
          onSelected: (action) {
            if (action == 'generate') {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TailoredResumePage(job: application),
                ),
              );
            } else if (action == 'drive') {
              _uploadToDrive(application);
            } else if (action == 'versions') {
              _showVersions(application);
            } else if (_applicationStatuses.contains(action)) {
              _updateApplicationStatus(application, action);
            } else {
              _downloadDocument(application, action);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'generate',
              child: Text('Generar CV actualizado'),
            ),
            if (application['generated_cv'] != null) ...[
              const PopupMenuItem(value: 'pdf', child: Text('Descargar PDF')),
              const PopupMenuItem(value: 'docx', child: Text('Descargar DOCX')),
              const PopupMenuItem(
                value: 'drive',
                child: Text('Guardar en Google Drive'),
              ),
            ],
            if ((application['generated_versions'] as List<dynamic>? ?? [])
                .isNotEmpty)
              const PopupMenuItem(
                value: 'versions',
                child: Text('Ver versiones guardadas'),
              ),
            const PopupMenuDivider(),
            ..._applicationStatuses.map(
              (status) =>
                  PopupMenuItem(value: status, child: Text('Estado: $status')),
            ),
          ],
        ),
      ),
    );
  }
}
