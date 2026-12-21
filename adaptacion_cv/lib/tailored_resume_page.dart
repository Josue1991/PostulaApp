import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TailoredResumePage extends StatefulWidget {
  const TailoredResumePage({required this.job, this.initialDraft, super.key});

  final Map<String, dynamic> job;
  final Map<String, dynamic>? initialDraft;

  @override
  State<TailoredResumePage> createState() => _TailoredResumePageState();
}

class _TailoredResumePageState extends State<TailoredResumePage> {
  final _headline = TextEditingController();
  final _summary = TextEditingController();
  final _skills = TextEditingController();
  final _education = TextEditingController();
  final _certifications = TextEditingController();
  final _coverLetter = TextEditingController();
  final _experienceControllers = <TextEditingController>[];
  Map<String, dynamic> _draft = {};
  Map<String, dynamic> _masterProfile = {};
  String _language = 'es';
  String _status = 'Generando propuesta...';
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
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    for (final controller in _experienceControllers) {
      controller.dispose();
    }
    _experienceControllers.clear();
    if (mounted) setState(() => _loading = true);
    try {
      final profileResponse = await http.get(
        Uri.parse('$_apiBaseUrl/api/v1/profile'),
      );
      final profile = jsonDecode(profileResponse.body);
      if (profile == null) {
        throw Exception('Primero guarda tu perfil profesional');
      }
      _masterProfile = profile as Map<String, dynamic>;
      _education.text = (profile['education'] as List<dynamic>? ?? [])
          .map((item) {
            final degree = item['degree'] as String? ?? '';
            final institution = item['institution'] as String? ?? '';
            final period = item['period'] as String? ?? '';
            return [
              degree,
              institution,
              period,
            ].where((value) => value.isNotEmpty).join(' — ');
          })
          .join('\n');
      _certifications.text = (profile['certifications'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .join('\n');
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/tailoring/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'profile': profile,
          'job_description': widget.job['description'],
          'language': _language,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('No se pudo generar la propuesta');
      }
      var data = jsonDecode(response.body) as Map<String, dynamic>;
      if (_language == 'en') {
        try {
          final translationResponse = await http.post(
            Uri.parse('$_apiBaseUrl/api/v1/ai/translate-resume'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'draft': data}),
          );
          if (translationResponse.statusCode == 200) {
            data = jsonDecode(translationResponse.body) as Map<String, dynamic>;
          } else {
            data['warnings'] = [
              ...(data['warnings'] as List<dynamic>? ?? []),
              'No se pudo traducir automáticamente; revisa el contenido original.',
            ];
          }
        } catch (_) {
          data['warnings'] = [
            ...(data['warnings'] as List<dynamic>? ?? []),
            'No se pudo traducir automáticamente; revisa el contenido original.',
          ];
        }
      }
      if (widget.initialDraft != null) {
        data = Map<String, dynamic>.from(widget.initialDraft!);
        _language = data['language'] as String? ?? _language;
      }
      _draft = data;
      _headline.text = data['headline'] as String? ?? '';
      _summary.text = data['summary'] as String? ?? '';
      _skills.text = (data['skills'] as List<dynamic>? ?? [])
          .map(
            (skill) => skill is String ? skill : skill['name'] as String? ?? '',
          )
          .join(', ');
      for (final experience in data['experiences'] as List<dynamic>? ?? []) {
        _experienceControllers.add(
          TextEditingController(
            text: experience['description'] as String? ?? '',
          ),
        );
      }
      if (mounted) {
        setState(() {
          final warnings = (data['warnings'] as List<dynamic>? ?? [])
              .map((warning) => warning.toString())
              .join(' ');
          _status = warnings.isEmpty ? 'Revisa y edita la propuesta' : warnings;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _status = error.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  Future<void> _approveDraft() async {
    final applicationId = widget.job['id'];
    final draft = Map<String, dynamic>.from(_draft)
      ..['headline'] = _headline.text.trim()
      ..['summary'] = _summary.text.trim()
      ..['cover_letter'] = _coverLetter.text.trim()
      ..['language'] = _language
      ..['skills'] = _skills.text
          .split(',')
          .map((skill) => skill.trim())
          .where((skill) => skill.isNotEmpty)
          .map((skill) => {'name': skill})
          .toList();
    if (applicationId == null) {
      setState(
        () => _status = 'Borrador aprobado para continuar con la exportación',
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final response = await http.patch(
        Uri.parse('$_apiBaseUrl/api/v1/applications/$applicationId/generated'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'draft': draft}),
      );
      if (response.statusCode != 200) {
        throw Exception('No se pudo guardar el CV generado');
      }
      if (mounted) {
        setState(() {
          _draft = draft;
          _status = 'CV aprobado y guardado en la postulación';
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _status = error.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  void _generateCoverLetter() {
    final company = widget.job['company'] as String? ?? 'la empresa';
    final title = widget.job['title'] as String? ?? 'el cargo';
    final summary = _summary.text.trim();
    if (_language == 'en') {
      _coverLetter.text =
          'Dear Hiring Team at $company,\n\n'
          'I am writing to express my interest in the $title position. '
          '${summary.isEmpty ? 'My professional background aligns with the requirements of this opportunity.' : summary}\n\n'
          'I would welcome the opportunity to discuss how my experience can contribute to your team.\n\n'
          'Sincerely,\n${widget.job['full_name'] ?? 'Candidate'}';
    } else {
      _coverLetter.text =
          'Estimado equipo de $company:\n\n'
          'Me gustaría expresar mi interés en la posición de $title. '
          '${summary.isEmpty ? 'Mi experiencia profesional se alinea con los requisitos de esta oportunidad.' : summary}\n\n'
          'Quedo atento a la oportunidad de conversar sobre cómo puedo contribuir al equipo.\n\n'
          'Cordialmente,\n${widget.job['full_name'] ?? 'Candidato'}';
    }
    setState(
      () => _status = 'Cover letter generada; revísala antes de aprobar',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar CV adaptado')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Oferta: ${widget.job['title']}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ExpansionTile(
                  title: const Text('Comparar con perfil maestro'),
                  subtitle: const Text('Revisa el origen de la información'),
                  children: [
                    ListTile(
                      title: const Text('Resumen original'),
                      subtitle: Text(
                        (_masterProfile['summary'] as String?)?.isNotEmpty ==
                                true
                            ? _masterProfile['summary'] as String
                            : 'Sin resumen registrado',
                      ),
                    ),
                    ListTile(
                      title: const Text('Tecnologías originales'),
                      subtitle: Text(
                        (_masterProfile['skills'] as List<dynamic>? ?? [])
                            .map(
                              (skill) => skill is String
                                  ? skill
                                  : (skill['name'] ?? '').toString(),
                            )
                            .where((skill) => skill.isNotEmpty)
                            .join(', '),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _language,
                  decoration: const InputDecoration(
                    labelText: 'Idioma del documento',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'es', child: Text('Español — CV')),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text('English — Resume'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _language = value);
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _loadDraft,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Regenerar con este idioma'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _headline,
                  decoration: const InputDecoration(
                    labelText: 'Titular',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _summary,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Resumen profesional',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skills,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Habilidades priorizadas',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Cover letter',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _coverLetter,
                  maxLines: 10,
                  decoration: const InputDecoration(
                    labelText: 'Carta de presentación',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _generateCoverLetter,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generar cover letter'),
                ),
                const SizedBox(height: 24),
                Text(
                  'Educación',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _education,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Formación académica',
                    helperText: 'Una formación por línea',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Certificaciones',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _certifications,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Certificaciones',
                    helperText: 'Una certificación por línea',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Experiencia',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ..._experienceControllers.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: entry.value,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Responsabilidades ${entry.key + 1}',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _approveDraft,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Aprobar borrador'),
                ),
                const SizedBox(height: 12),
                Text(_status, textAlign: TextAlign.center),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _headline.dispose();
    _summary.dispose();
    _skills.dispose();
    _education.dispose();
    _certifications.dispose();
    _coverLetter.dispose();
    for (final controller in _experienceControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
