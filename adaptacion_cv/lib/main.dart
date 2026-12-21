import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'job_offers_page.dart';
import 'document_upload_page.dart';
import 'applications_page.dart';

void main() => runApp(const AiCvTailorApp());

class AiCvTailorApp extends StatelessWidget {
  const AiCvTailorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI CV Tailor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _ExperienceForm {
  final company = TextEditingController();
  final role = TextEditingController();
  final startDate = TextEditingController();
  final endDate = TextEditingController();
  final description = TextEditingController();

  Map<String, dynamic> toJson() => {
    'company': company.text.trim(),
    'role': role.text.trim(),
    'start_date': startDate.text.trim(),
    'end_date': endDate.text.trim().isEmpty ? null : endDate.text.trim(),
    'description': description.text.trim(),
  };

  void dispose() {
    company.dispose();
    role.dispose();
    startDate.dispose();
    endDate.dispose();
    description.dispose();
  }
}

class _EducationForm {
  final institution = TextEditingController();
  final degree = TextEditingController();
  final startDate = TextEditingController();
  final endDate = TextEditingController();

  Map<String, dynamic> toJson() => {
    'institution': institution.text.trim(),
    'degree': degree.text.trim(),
    'start_date': startDate.text.trim().isEmpty ? null : startDate.text.trim(),
    'end_date': endDate.text.trim().isEmpty ? null : endDate.text.trim(),
  };

  void dispose() {
    institution.dispose();
    degree.dispose();
    startDate.dispose();
    endDate.dispose();
  }
}

class _SkillForm {
  final name = TextEditingController();
  final years = TextEditingController();
  final evidence = TextEditingController();
  String level = 'No especificado';

  Map<String, dynamic> toJson() => {
    'name': name.text.trim(),
    'level': level,
    'years_experience': years.text.trim().isEmpty
        ? null
        : double.tryParse(years.text.trim()),
    'evidence': evidence.text.trim().isEmpty ? null : evidence.text.trim(),
  };

  void dispose() {
    name.dispose();
    years.dispose();
    evidence.dispose();
  }
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _headline = TextEditingController();
  final _summary = TextEditingController();
  final _certifications = TextEditingController();
  final _skills = <_SkillForm>[];
  final _experiences = <_ExperienceForm>[];
  final _education = <_EducationForm>[];
  String _status = 'Perfil no cargado';
  bool _loading = false;
  bool _summaryGenerating = false;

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
    _addExperience();
    _addEducation();
    _addSkill();
    _loadProfile();
  }

  void _addExperience() => setState(() => _experiences.add(_ExperienceForm()));

  void _removeExperience(int index) {
    final experience = _experiences.removeAt(index);
    experience.dispose();
    setState(() {});
  }

  void _addEducation() => setState(() => _education.add(_EducationForm()));

  void _removeEducation(int index) {
    final education = _education.removeAt(index);
    education.dispose();
    setState(() {});
  }

  void _addSkill() => setState(() => _skills.add(_SkillForm()));

  void _removeSkill(int index) {
    final skill = _skills.removeAt(index);
    skill.dispose();
    setState(() {});
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final response = await http.get(Uri.parse('$_apiBaseUrl/api/v1/profile'));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>?;
      if (data != null) {
        _name.text = data['full_name'] ?? '';
        _email.text = data['email'] ?? '';
        _phone.text = data['phone'] ?? '';
        _location.text = data['location'] ?? '';
        _headline.text = data['headline'] ?? '';
        _summary.text = data['summary'] ?? '';
        _setSkills(data['skills'] as List<dynamic>? ?? []);
        _certifications.text = (data['certifications'] as List<dynamic>? ?? [])
            .join(', ');
      }
      if (mounted) setState(() => _status = 'Perfil cargado');
    } catch (_) {
      if (mounted) setState(() => _status = 'API no disponible');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyProfileDraft(Map<String, dynamic> draft) {
    _name.text = draft['full_name'] as String? ?? _name.text;
    _email.text = draft['email'] as String? ?? _email.text;
    _phone.text = draft['phone'] as String? ?? _phone.text;
    _summary.text = draft['summary'] as String? ?? _summary.text;
    _setSkills(draft['skills'] as List<dynamic>? ?? []);
    _certifications.text = (draft['certifications'] as List<dynamic>? ?? [])
        .join(', ');
    for (final experience in _experiences) {
      experience.dispose();
    }
    _experiences.clear();
    for (final item in (draft['experiences'] as List<dynamic>? ?? [])) {
      final data = item as Map<String, dynamic>;
      final experience = _ExperienceForm()
        ..company.text = data['company'] as String? ?? ''
        ..role.text = data['role'] as String? ?? ''
        ..startDate.text = data['start_date'] as String? ?? ''
        ..endDate.text = data['end_date'] as String? ?? ''
        ..description.text = data['description'] as String? ?? '';
      _experiences.add(experience);
    }
    if (_experiences.isEmpty) _experiences.add(_ExperienceForm());
    for (final education in _education) {
      education.dispose();
    }
    _education.clear();
    for (final item in (draft['education'] as List<dynamic>? ?? [])) {
      final data = item as Map<String, dynamic>;
      final education = _EducationForm()
        ..institution.text = data['institution'] as String? ?? ''
        ..degree.text = data['degree'] as String? ?? ''
        ..startDate.text = data['start_date'] as String? ?? ''
        ..endDate.text = data['end_date'] as String? ?? '';
      _education.add(education);
    }
    if (_education.isEmpty) _education.add(_EducationForm());
    setState(
      () => _status = 'Borrador cargado; revisa los datos antes de guardar',
    );
  }

  void _setSkills(List<dynamic> values) {
    for (final skill in _skills) {
      skill.dispose();
    }
    _skills.clear();
    for (final item in values) {
      final data = item is String
          ? {'name': item}
          : item as Map<String, dynamic>;
      final skill = _SkillForm()
        ..name.text = data['name'] as String? ?? ''
        ..level = data['level'] as String? ?? 'No especificado'
        ..years.text = data['years_experience']?.toString() ?? ''
        ..evidence.text = data['evidence'] as String? ?? '';
      _skills.add(skill);
    }
    if (_skills.isEmpty) _skills.add(_SkillForm());
  }

  Future<void> _generateSummary() async {
    final name = _name.text.trim();
    final headline = _headline.text.trim();
    final skills = _skills
        .map((skill) => skill.name.text.trim())
        .where((skill) => skill.isNotEmpty)
        .take(8)
        .toList();
    final experiences = _experiences
        .map((experience) => experience.role.text.trim())
        .where((role) => role.isNotEmpty)
        .take(3)
        .toList();

    if (name.isEmpty &&
        headline.isEmpty &&
        skills.isEmpty &&
        experiences.isEmpty) {
      setState(
        () => _status = 'Completa algunos datos antes de generar el resumen',
      );
      return;
    }

    setState(() => _summaryGenerating = true);
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/ai/summary'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'language': 'es',
          'profile': {
            'full_name': name,
            'email': _email.text.trim(),
            'headline': headline,
            'summary': _summary.text.trim().isEmpty
                ? null
                : _summary.text.trim(),
            'skills': _skills
                .where((skill) => skill.name.text.trim().isNotEmpty)
                .map((skill) => skill.toJson())
                .toList(),
            'experiences': _experiences
                .where(
                  (experience) => experience.company.text.trim().isNotEmpty,
                )
                .map((experience) => experience.toJson())
                .toList(),
            'education': [],
            'certifications': [],
          },
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _summary.text = data['text'] as String? ?? _summary.text;
        if (mounted) {
          setState(() {
            _summaryGenerating = false;
            _status = 'Resumen generado con IA; revísalo antes de guardar';
          });
        }
        return;
      }
    } catch (_) {
      // Si Ollama no está disponible, continúa con el generador local.
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));

    final introduction = headline.isNotEmpty
        ? headline
        : 'Profesional orientado a resultados';
    final experienceText = experiences.isEmpty
        ? ''
        : ' Cuenta con experiencia como ${experiences.join(', ')}.';
    final skillsText = skills.isEmpty ? '' : ' Maneja ${skills.join(', ')}.';
    _summary.text =
        '${name.isEmpty ? 'Profesional' : name} es $introduction.$experienceText$skillsText';

    if (mounted) {
      setState(() {
        _summaryGenerating = false;
        _status = 'Resumen generado; revísalo antes de guardar';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _status = 'Guardando...';
    });
    final profile = {
      'full_name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'headline': _headline.text.trim().isEmpty ? null : _headline.text.trim(),
      'summary': _summary.text.trim().isEmpty ? null : _summary.text.trim(),
      'skills': _skills
          .where((skill) => skill.name.text.trim().isNotEmpty)
          .map((skill) => skill.toJson())
          .toList(),
      'certifications': _certifications.text
          .split(',')
          .map((certification) => certification.trim())
          .where((certification) => certification.isNotEmpty)
          .toList(),
      'experiences': _experiences
          .where((experience) => experience.company.text.trim().isNotEmpty)
          .map((experience) => experience.toJson())
          .toList(),
      'education': _education
          .where((education) => education.institution.text.trim().isNotEmpty)
          .map((education) => education.toJson())
          .toList(),
    };
    try {
      final response = await http.put(
        Uri.parse('$_apiBaseUrl/api/v1/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profile),
      );
      if (!mounted) return;
      setState(
        () => _status = response.statusCode == 200
            ? 'Perfil guardado correctamente'
            : 'Error al guardar (${response.statusCode})',
      );
    } catch (_) {
      if (mounted) setState(() => _status = 'No se pudo conectar con la API');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator:
          validator ??
          (required
              ? (value) => value == null || value.trim().isEmpty
                    ? 'Campo requerido'
                    : null
              : null),
    );
  }

  Widget _experienceCard(int index) {
    final experience = _experiences[index];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Experiencia ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => _removeExperience(index),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            _field(experience.company, 'Empresa', required: true),
            const SizedBox(height: 12),
            _field(experience.role, 'Cargo', required: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _field(experience.startDate, 'Inicio', required: true),
                ),
                const SizedBox(width: 12),
                Expanded(child: _field(experience.endDate, 'Fin (opcional)')),
              ],
            ),
            const SizedBox(height: 12),
            _field(
              experience.description,
              'Responsabilidades y logros',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _educationCard(int index) {
    final education = _education[index];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Formación ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => _removeEducation(index),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            _field(education.institution, 'Institución', required: true),
            const SizedBox(height: 12),
            _field(education.degree, 'Título o programa', required: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _field(education.startDate, 'Inicio')),
                const SizedBox(width: 12),
                Expanded(child: _field(education.endDate, 'Fin')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skillCard(int index) {
    final skill = _skills[index];
    const levels = [
      'Básico',
      'Intermedio',
      'Avanzado',
      'Experto',
      'No especificado',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _field(skill.name, 'Tecnología', required: true),
                ),
                IconButton(
                  onPressed: () => _removeSkill(index),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: levels.contains(skill.level)
                  ? skill.level
                  : levels.last,
              decoration: const InputDecoration(
                labelText: 'Nivel',
                border: OutlineInputBorder(),
              ),
              items: levels
                  .map(
                    (level) =>
                        DropdownMenuItem(value: level, child: Text(level)),
                  )
                  .toList(),
              validator: (value) => value == null || value == levels.last
                  ? 'Selecciona un nivel para esta tecnología'
                  : null,
              onChanged: (value) =>
                  setState(() => skill.level = value ?? levels.last),
            ),
            const SizedBox(height: 12),
            _field(skill.years, 'Años de experiencia (opcional)'),
            const SizedBox(height: 12),
            _field(
              skill.evidence,
              'Evidencia o proyectos (opcional)',
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil profesional'),
        actions: [
          IconButton(
            tooltip: 'Historial de postulaciones',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ApplicationsPage())),
            icon: const Icon(Icons.assignment_outlined),
          ),
          IconButton(
            tooltip: 'Cargar CV',
            onPressed: () async {
              final draft = await Navigator.of(context)
                  .push<Map<String, dynamic>>(
                    MaterialPageRoute(
                      builder: (_) => const DocumentUploadPage(),
                    ),
                  );
              if (draft != null && mounted) _applyProfileDraft(draft);
            },
            icon: const Icon(Icons.upload_file),
          ),
          IconButton(
            tooltip: 'Ofertas guardadas',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const JobOffersPage())),
            icon: const Icon(Icons.list_alt_outlined),
          ),
          IconButton(
            tooltip: 'Nueva oferta laboral',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const JobOfferPage())),
            icon: const Icon(Icons.work_outline),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Datos personales',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _field(_name, 'Nombre completo', required: true),
            const SizedBox(height: 12),
            _field(
              _email,
              'Correo electrónico',
              required: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campo requerido';
                }
                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(value.trim())) {
                  return 'Ingresa un correo válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _field(_phone, 'Teléfono'),
            const SizedBox(height: 12),
            _field(_location, 'Ciudad / país'),
            const SizedBox(height: 24),
            Text(
              'Resumen profesional',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _field(_headline, 'Titular profesional'),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _field(_summary, 'Resumen', maxLines: 5)),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Generar resumen profesional',
                  onPressed: _summaryGenerating ? null : _generateSummary,
                  icon: _summaryGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Tecnologías y habilidades',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ..._skills.asMap().entries.map((entry) => _skillCard(entry.key)),
            OutlinedButton.icon(
              onPressed: _addSkill,
              icon: const Icon(Icons.add),
              label: const Text('Agregar tecnología'),
            ),
            const SizedBox(height: 12),
            _field(_certifications, 'Certificaciones separadas por comas'),
            const SizedBox(height: 24),
            Text(
              'Experiencia laboral',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ..._experiences.asMap().entries.map(
              (entry) => _experienceCard(entry.key),
            ),
            OutlinedButton.icon(
              onPressed: _addExperience,
              icon: const Icon(Icons.add),
              label: const Text('Agregar experiencia'),
            ),
            const SizedBox(height: 24),
            Text('Educación', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ..._education.asMap().entries.map(
              (entry) => _educationCard(entry.key),
            ),
            OutlinedButton.icon(
              onPressed: _addEducation,
              icon: const Icon(Icons.add),
              label: const Text('Agregar formación'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _saveProfile,
              icon: const Icon(Icons.save_outlined),
              label: Text(_loading ? 'Procesando...' : 'Guardar perfil'),
            ),
            const SizedBox(height: 12),
            Text(_status, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _location.dispose();
    _headline.dispose();
    _summary.dispose();
    for (final skill in _skills) {
      skill.dispose();
    }
    _certifications.dispose();
    for (final experience in _experiences) {
      experience.dispose();
    }
    for (final education in _education) {
      education.dispose();
    }
    super.dispose();
  }
}

class JobOfferPage extends StatefulWidget {
  const JobOfferPage({super.key});

  @override
  State<JobOfferPage> createState() => _JobOfferPageState();
}

class _JobOfferPageState extends State<JobOfferPage> {
  final _formKey = GlobalKey<FormState>();
  final _company = TextEditingController();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _sourceUrl = TextEditingController();
  bool _loading = false;
  String _status = '';

  String get _apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  Future<void> _saveJob() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _status = 'Guardando oferta...';
    });
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/jobs'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'company': _company.text.trim(),
          'title': _title.text.trim(),
          'description': _description.text.trim(),
          'source_url': _sourceUrl.text.trim().isEmpty
              ? null
              : _sourceUrl.text.trim(),
        }),
      );
      if (!mounted) return;
      setState(
        () => _status = response.statusCode == 201
            ? 'Oferta guardada correctamente'
            : 'Error al guardar (${response.statusCode})',
      );
      if (response.statusCode == 201) {
        _formKey.currentState!.reset();
        _company.clear();
        _title.clear();
        _description.clear();
        _sourceUrl.clear();
      }
    } catch (_) {
      if (mounted) setState(() => _status = 'No se pudo conectar con la API');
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
      appBar: AppBar(title: const Text('Nueva oferta laboral')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('Registra una vacante para analizarla posteriormente.'),
            const SizedBox(height: 24),
            _field(_company, 'Empresa', required: true),
            const SizedBox(height: 12),
            _field(_title, 'Cargo', required: true),
            const SizedBox(height: 12),
            _field(
              _description,
              'Descripción de la oferta',
              required: true,
              maxLines: 10,
            ),
            const SizedBox(height: 12),
            _field(_sourceUrl, 'URL de la oferta (opcional)'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _saveJob,
              icon: const Icon(Icons.save_outlined),
              label: Text(_loading ? 'Procesando...' : 'Guardar oferta'),
            ),
            const SizedBox(height: 12),
            Text(_status, textAlign: TextAlign.center),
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
    super.dispose();
  }
}
