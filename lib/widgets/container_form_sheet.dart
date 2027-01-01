import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../data/repositories/container_repository.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import 'app_icons.dart';

/// Abre la hoja modal para crear, editar o archivar un Estudio o Proyecto.
Future<bool?> showContainerFormSheet(
  BuildContext context, {
  required AppDatabase database,
  required ContainerType initialType,
  ContainerItem? initialContainer,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => ContainerFormSheet(
      database: database,
      initialType: initialType,
      initialContainer: initialContainer,
    ),
  );
}

class ContainerFormSheet extends StatefulWidget {
  const ContainerFormSheet({
    super.key,
    required this.database,
    required this.initialType,
    this.initialContainer,
  });

  final AppDatabase database;
  final ContainerType initialType;
  final ContainerItem? initialContainer;

  @override
  State<ContainerFormSheet> createState() => _ContainerFormSheetState();
}

class _ContainerFormSheetState extends State<ContainerFormSheet> {
  late final ContainerRepository _repo;
  late final TextEditingController _nameController;
  late final TextEditingController _phaseController;
  late final TextEditingController _notesController;

  late ContainerType _type;
  late String _iconKey;
  DateTime? _targetDate;
  late bool _archived;
  String? _nameError;
  bool _saving = false;

  bool get _isEditing => widget.initialContainer != null;
  bool get _isStudy => _type == ContainerType.study;

  @override
  void initState() {
    super.initState();
    _repo = ContainerRepository(widget.database);
    final item = widget.initialContainer;
    _type = item?.type ?? widget.initialType;
    _nameController = TextEditingController(text: item?.name ?? '');
    _phaseController = TextEditingController(text: item?.phaseOrTerm ?? '');
    _notesController = TextEditingController(text: item?.notesMd ?? '');
    _iconKey =
        item?.iconKey ?? (_isStudy ? AppIcons.graduation : AppIcons.rocket);
    _targetDate = item?.targetDate;
    _archived = item?.archived ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phaseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? normalizeDate(DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = normalizeDate(picked));
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Escribe un nombre');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    final phase = _phaseController.text.trim();
    final phaseValue = phase.isEmpty ? null : phase;

    if (_isEditing) {
      await _repo.update(
        ContainersCompanion(
          id: Value(widget.initialContainer!.id),
          name: Value(name),
          type: Value(_type),
          iconKey: Value(_iconKey),
          phaseOrTerm: Value(phaseValue),
          targetDate: Value(_targetDate),
          notesMd: Value(_notesController.text),
          archived: Value(_archived),
        ),
      );
    } else {
      await _repo.create(
        ContainersCompanion.insert(
          name: name,
          type: _type,
          iconKey: Value(_iconKey),
          phaseOrTerm: Value(phaseValue),
          targetDate: Value(_targetDate),
          notesMd: Value(_notesController.text),
        ),
      );
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final item = widget.initialContainer;
    if (item == null) return;
    await _repo.delete(item.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    _isEditing
                        ? (_isStudy ? 'Editar estudio' : 'Editar proyecto')
                        : (_isStudy ? 'Nuevo estudio' : 'Nuevo proyecto'),
                    style: textTheme.titleLarge,
                  ),
                  const Spacer(),
                  if (_isEditing)
                    IconButton(
                      onPressed: _delete,
                      tooltip: 'Eliminar',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.textMuted,
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('container_name_field'),
                controller: _nameController,
                autofocus: !_isEditing,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  hintText: _isStudy
                      ? 'Ej. Bases de Datos'
                      : 'Ej. MVP App Mínima',
                  errorText: _nameError,
                  fillColor: AppColors.background,
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _TypeChoiceChip(
                      label: 'Estudio',
                      iconKey: AppIcons.graduation,
                      selected: _type == ContainerType.study,
                      onTap: () => setState(() => _type = ContainerType.study),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChoiceChip(
                      label: 'Proyecto',
                      iconKey: AppIcons.rocket,
                      selected: _type == ContainerType.project,
                      onTap: () =>
                          setState(() => _type = ContainerType.project),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('container_phase_field'),
                controller: _phaseController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: _isStudy
                      ? 'Curso / Cuatrimestre (opcional)'
                      : 'Fase actual (opcional)',
                  hintText: _isStudy ? 'Ej. 2026-2' : 'Ej. Fase 3B · UI Áreas',
                  fillColor: AppColors.background,
                ),
              ),
              const SizedBox(height: 10),
              Material(
                color: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.mdAll,
                  side: BorderSide(
                    color: _targetDate != null
                        ? AppColors.secondary
                        : AppColors.borderSubtle,
                  ),
                ),
                child: InkWell(
                  key: const ValueKey('container_target_date_button'),
                  borderRadius: AppRadii.mdAll,
                  onTap: _pickTargetDate,
                  child: SizedBox(
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          AppIcon(
                            AppIcons.calendar,
                            size: 16,
                            color: _targetDate != null
                                ? AppColors.accent
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _targetDate != null
                                  ? '${_isStudy ? 'Examen' : 'Fecha objetivo'}: ${formatShortDateEs(_targetDate!)}'
                                  : (_isStudy
                                        ? 'Fecha próximo examen (opcional)'
                                        : 'Fecha objetivo (opcional)'),
                              style: TextStyle(
                                color: _targetDate != null
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (_targetDate != null)
                            GestureDetector(
                              onTap: () => setState(() => _targetDate = null),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('ICONO', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppIcons.allKeys.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final key = AppIcons.allKeys[index];
                    final selected = key == _iconKey;
                    return InkWell(
                      borderRadius: AppRadii.smAll,
                      onTap: () => setState(() => _iconKey = key),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.secondary
                              : AppColors.background,
                          borderRadius: AppRadii.smAll,
                          border: Border.all(
                            color: selected
                                ? AppColors.accent
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Center(
                          child: AppIcon(
                            key,
                            size: 20,
                            color: selected
                                ? AppColors.accent
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('container_notes_field'),
                controller: _notesController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Notas Markdown (opcional)',
                  hintText: '# Resumen\n- Temario o decisiones clave…',
                  fillColor: AppColors.background,
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 8),
                if (widget.initialContainer!.archived)
                  OutlinedButton(
                    key: const ValueKey('container_form_unarchive_button'),
                    onPressed: _saving
                        ? null
                        : () async {
                            await _repo.setArchived(
                              widget.initialContainer!.id,
                              archived: false,
                            );
                            if (context.mounted) Navigator.of(context).pop(true);
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.secondary),
                      minimumSize: const Size.fromHeight(44),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: const Text(
                      'Desarchivar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _archived,
                    activeThumbColor: AppColors.accent,
                    activeTrackColor: AppColors.secondary,
                    title: Text('Archivar', style: textTheme.bodyMedium),
                    subtitle: Text(
                      'Ocultar de la lista activa sin perder sus tareas',
                      style: textTheme.bodySmall,
                    ),
                    onChanged: (v) => setState(() => _archived = v),
                  ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('save_container_button'),
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                  ),
                ),
                child: Text(
                  _isEditing ? 'Guardar cambios' : 'Crear',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChoiceChip extends StatelessWidget {
  const _TypeChoiceChip({
    required this.label,
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondary : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.borderSubtle,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                iconKey,
                size: 16,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
