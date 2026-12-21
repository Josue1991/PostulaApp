import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'tailored_resume_page.dart';

class JobOffersPage extends StatefulWidget {
  const JobOffersPage({super.key});

  @override
  State<JobOffersPage> createState() => _JobOffersPageState();
}

class _JobOffersPageState extends State<JobOffersPage> {
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;
  String? _error;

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
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await http.get(Uri.parse('$_apiBaseUrl/api/v1/jobs'));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = jsonDecode(response.body) as List<dynamic>;
      if (mounted) {
        setState(() => _jobs = data.cast<Map<String, dynamic>>());
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudieron cargar las ofertas');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _analyzeJob(Map<String, dynamic> job) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/analysis/job'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'description': job['description']}),
      );
      if (!mounted) return;
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final analysis = jsonDecode(response.body) as Map<String, dynamic>;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Análisis: ${job['title']}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _analysisSection('Tecnologías', analysis['technologies']),
                _analysisSection('Palabras clave', analysis['keywords']),
                _analysisSection(
                  'Responsabilidades',
                  analysis['responsibilities'],
                ),
                _analysisSection(
                  'Requisitos obligatorios',
                  analysis['mandatory_requirements'],
                ),
                _analysisSection(
                  'Requisitos deseables',
                  analysis['desirable_requirements'],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo analizar la oferta')),
        );
      }
    }
  }

  Future<void> _matchJob(Map<String, dynamic> job) async {
    try {
      final profileResponse = await http.get(
        Uri.parse('$_apiBaseUrl/api/v1/profile'),
      );
      if (profileResponse.statusCode != 200) {
        throw Exception('No se pudo cargar el perfil');
      }
      final profile = jsonDecode(profileResponse.body);
      if (profile == null) {
        throw Exception('Primero guarda tu perfil profesional');
      }
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/v1/analysis/match'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'profile': profile,
          'job_description': job['description'],
        }),
      );
      if (!mounted || response.statusCode != 200) {
        throw Exception('No se pudo calcular la compatibilidad');
      }
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Compatibilidad estimada'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    '${result['score']}%',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                const SizedBox(height: 16),
                _analysisSection('Coincidencias', result['matches']),
                _analysisSection('Brechas', result['gaps']),
                Text(result['explanation'] as String? ?? ''),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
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

  Future<void> _tailorJob(Map<String, dynamic> job) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TailoredResumePage(job: job)));
  }

  Widget _analysisSection(String title, dynamic values) {
    final items = (values as List<dynamic>? ?? []).cast<String>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(items.isEmpty ? 'No identificado' : items.join(', ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas guardadas'),
        actions: [
          IconButton(
            onPressed: _loadJobs,
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _jobs.isEmpty
          ? const Center(child: Text('Aún no hay ofertas guardadas'))
          : RefreshIndicator(
              onRefresh: _loadJobs,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _jobs.length,
                itemBuilder: (context, index) {
                  final job = _jobs[index];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.work_outline),
                      ),
                      title: Text(job['title'] as String? ?? ''),
                      subtitle: Text(job['company'] as String? ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Analizar oferta',
                            onPressed: () => _analyzeJob(job),
                            icon: const Icon(Icons.analytics_outlined),
                          ),
                          IconButton(
                            tooltip: 'Comparar con mi perfil',
                            onPressed: () => _matchJob(job),
                            icon: const Icon(Icons.compare_arrows),
                          ),
                          IconButton(
                            tooltip: 'Generar propuesta de CV',
                            onPressed: () => _tailorJob(job),
                            icon: const Icon(Icons.auto_awesome_outlined),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
