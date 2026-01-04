import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/wish.dart';
import '../providers/wish_provider.dart';

class AddEditWishScreen extends StatefulWidget {
  final Wish? wish;

  const AddEditWishScreen({Key? key, this.wish}) : super(key: key);

  @override
  State<AddEditWishScreen> createState() => _AddEditWishScreenState();
}

class _AddEditWishScreenState extends State<AddEditWishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _selectedDeadline;
  double _intensity = 5.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.wish != null) {
      _titleController.text = widget.wish!.title;
      _descriptionController.text = widget.wish!.description ?? '';
      _selectedDeadline = widget.wish!.deadline;
      _intensity = widget.wish!.intensity.toDouble();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)), // 10 years
    );

    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  Future<void> _saveWish() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final wishProvider = Provider.of<WishProvider>(context, listen: false);

    final wish = Wish(
      id: widget.wish?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      deadline: _selectedDeadline,
      intensity: _intensity.round(),
      createdAt: widget.wish?.createdAt ?? DateTime.now(),
    );

    final result = widget.wish == null
        ? await wishProvider.addWish(wish)
        : await wishProvider.updateWish(wish);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result.isValid) {
      Navigator.pop(context);
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Erro de Validação'),
          content: Text(result.message ?? 'Erro desconhecido'),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Color _getIntensityColor(double intensity, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rounded = intensity.round();

    // Gradient from gray (1) to green (10)
    switch (rounded) {
      case 1:
        return isDark ? Colors.grey[700]! : Colors.grey[400]!;
      case 2:
        return isDark ? Colors.grey[600]! : Colors.grey[500]!;
      case 3:
        return isDark ? Colors.blueGrey[600]! : Colors.blueGrey[400]!;
      case 4:
        return isDark ? Colors.teal[700]! : Colors.teal[300]!;
      case 5:
        return isDark ? Colors.teal[600]! : Colors.teal[400]!;
      case 6:
        return isDark ? Colors.green[700]! : Colors.green[400]!;
      case 7:
        return isDark ? Colors.green[600]! : Colors.green[500]!;
      case 8:
        return isDark ? Colors.lightGreen[700]! : Colors.lightGreen[600]!;
      case 9:
        return isDark ? Colors.lightGreen[600]! : Colors.lightGreen[700]!;
      case 10:
        return isDark ? Colors.greenAccent[400]! : Colors.green[800]!;
      default:
        return isDark ? Colors.grey[700]! : Colors.grey[400]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.wish != null;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Desejo' : 'Novo Desejo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Título *',
                        hintText: 'Digite o título do desejo',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'O título é obrigatório';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Descrição (opcional)',
                        hintText: 'Digite uma descrição detalhada',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: InkWell(
                        onTap: _selectDeadline,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Data Limite (opcional)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedDeadline != null
                                          ? dateFormat.format(
                                              _selectedDeadline!,
                                            )
                                          : 'Nenhuma data selecionada',
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                              if (_selectedDeadline != null)
                                IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() => _selectedDeadline = null);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Intensidade do Desejo',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('1 (Baixa)'),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getIntensityColor(
                                      _intensity,
                                      context,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${_intensity.round()}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                const Text('10 (Alta)'),
                              ],
                            ),
                            Slider(
                              value: _intensity,
                              min: 1,
                              max: 10,
                              divisions: 9,
                              activeColor: _getIntensityColor(
                                _intensity,
                                context,
                              ),
                              onChanged: (value) {
                                setState(() => _intensity = value);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveWish,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        isEditing ? 'Atualizar Desejo' : 'Salvar Desejo',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
