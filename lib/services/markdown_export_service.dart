import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../domain/services/progress_service.dart';
import '../utils/date_formatters.dart';
import '../widgets/importance_badge.dart';

/// Exportador estructurado a Markdown por Estudio/Proyecto listo para agentes IA.
class MarkdownExportService {
  const MarkdownExportService();

  static const _progressService = ProgressService();

  static String slugify(String input) {
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    final lower = input.toLowerCase().trim();
    final ascii = lower.split('').map((c) => replacements[c] ?? c).join();
    final slug = ascii
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'contenedor' : slug;
  }

  String fileNameFor(ContainerItem container) => '${slugify(container.name)}.md';

  String generateMarkdown({
    required ContainerItem container,
    required List<Task> tasks,
  }) {
    final progress = _progressService.calculate(tasks);
    final isStudy = container.type == ContainerType.study;
    final buffer = StringBuffer();

    buffer.writeln('# ${container.name}');
    buffer.writeln();
    buffer.writeln('- **Tipo:** ${isStudy ? 'Estudio' : 'Proyecto'}');
    buffer.writeln(
      '- **Progreso:** ${progress.percentage} % (${progress.doneCount}/${progress.totalCount} finalizadas)',
    );
    if (container.phaseOrTerm != null &&
        container.phaseOrTerm!.trim().isNotEmpty) {
      buffer.writeln(
        '- **${isStudy ? 'Curso / Cuatrimestre' : 'Fase actual'}:** ${container.phaseOrTerm!.trim()}',
      );
    }
    if (container.targetDate != null) {
      buffer.writeln(
        '- **${isStudy ? 'Próximo examen' : 'Fecha objetivo'}:** ${formatDateOnly(container.targetDate!)}',
      );
    }

    final notes = container.notesMd.trim();
    if (notes.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('## Notas');
      buffer.writeln();
      buffer.writeln(notes);
    }

    const columns = [
      (status: KanbanStatus.inProgress, heading: 'En proceso'),
      (status: KanbanStatus.todo, heading: 'Por hacer'),
      (status: KanbanStatus.done, heading: 'Finalizado'),
    ];

    for (final col in columns) {
      final colTasks =
          tasks.where((t) => t.kanbanStatus == col.status).toList()
            ..sort(_comparePriority);

      buffer.writeln();
      buffer.writeln('## ${col.heading}');
      buffer.writeln();
      if (colTasks.isEmpty) {
        buffer.writeln('- *(Sin tareas)*');
        continue;
      }
      for (final task in colTasks) {
        final checkbox = col.status == KanbanStatus.done ? '[x]' : '[ ]';
        final tier = switch (ImportanceBadge.tierOf(task.importance)) {
          ImportanceTier.key => 'CLAVE',
          ImportanceTier.important => 'IMP',
          ImportanceTier.low => 'LEVE',
        };
        final dueSuffix = task.dueAt != null
            ? ' · Lím: ${formatDateOnly(task.dueAt!)} ${formatTime24(task.dueAt!)}'
            : '';
        buffer.writeln(
          '- $checkbox **${task.title}** [Imp: ${task.importance} | $tier]$dueSuffix',
        );
        final desc = task.description?.trim();
        if (desc != null && desc.isNotEmpty) {
          for (final line in desc.split('\n')) {
            buffer.writeln('  $line');
          }
        }
      }
    }

    return buffer.toString();
  }

  Future<File> writeMarkdownFile({
    required ContainerItem container,
    required List<Task> tasks,
  }) async {
    final content = generateMarkdown(container: container, tasks: tasks);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}${fileNameFor(container)}',
    );
    return file.writeAsString(content, encoding: utf8);
  }

  Future<void> exportAndShare({
    required ContainerItem container,
    required List<Task> tasks,
  }) async {
    final file = await writeMarkdownFile(container: container, tasks: tasks);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/markdown')],
        subject: '${container.name} (Markdown)',
      ),
    );
  }

  int _comparePriority(Task a, Task b) {
    final impCmp = b.importance.compareTo(a.importance);
    if (impCmp != 0) return impCmp;
    if (a.dueAt != null && b.dueAt != null) {
      final dueCmp = a.dueAt!.compareTo(b.dueAt!);
      if (dueCmp != 0) return dueCmp;
    } else if (a.dueAt != null) {
      return -1;
    } else if (b.dueAt != null) {
      return 1;
    }
    return a.id.compareTo(b.id);
  }
}
