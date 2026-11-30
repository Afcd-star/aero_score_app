// lib/src/features/events/presentation/widgets/event_form.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/events/data/di/event_providers.dart';
import 'package:aero_score_app/src/features/events/domain/entities/'
    'event_entity.dart';
import 'package:aero_score_app/src/features/events/presentation/providers/'
    'event_data_providers.dart';
import 'package:aero_score_app/src/features/events/presentation/providers/'
    'event_form_state.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/'
    'judge_selection_sheet.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/'
    'team_selection_sheet.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_avatar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_date_field.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_form.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_form_scaffold.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_input.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_select.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_textarea.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_time_field.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Formulario de creación y edición de un evento.
///
/// Sincroniza el borrador persistido con los controles, delega el envío en
/// el notificador de formulario y adopta el catálogo: hojas de selección
/// del catálogo abiertas por el vehículo nativo transparente, campos de
/// fecha y hora del catálogo, esqueletos durante la carga de jueces y
/// avisos por `AeroToast`. El indicador lineal de envío se retiró porque
/// el botón primario ya reporta carga con su propio estado.
///
/// Primitiva legítima declarada: el chip de juez adicional usa el
/// degradado de marca con texto blanco, superficie fija de marca y no
/// esquema ambiental, igual que los avatares de dos iniciales.
class AeroEventForm extends ConsumerStatefulWidget {
  /// Crea el formulario con el evento opcional y las devoluciones.
  const AeroEventForm({
    super.key,
    this.initialEvent,
    this.onSuccess,
    this.onCancel,
  });

  /// Evento en edición, nulo cuando el formulario crea uno nuevo.
  final EventEntity? initialEvent;

  /// Función que se invoca al completarse un guardado exitoso.
  final VoidCallback? onSuccess;

  /// Función que se invoca al cancelar la edición.
  final VoidCallback? onCancel;

  @override
  ConsumerState<AeroEventForm> createState() => _AeroEventFormState();
}

class _AeroEventFormState extends ConsumerState<AeroEventForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final FocusNode _nombreFocus;

  late final TextEditingController _ubicacionCtrl;
  late final FocusNode _ubicacionFocus;

  late final TextEditingController _descripcionCtrl;
  late final FocusNode _descripcionFocus;

  DateTime? _date;
  String? _time;
  EventCategory? _category;
  final List<TeamEntity> _selectedTeams = [];
  String? _principalJudgeId;
  String? _artistryJudgeId;
  String? _difficultyJudgeId;
  String? _executionJudgeId;
  final List<String> _additionalJudgeIds = [];

  @override
  void initState() {
    super.initState();
    _initControllersAndFocus();
    _setupFocusListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromDraft());
  }

  void _initControllersAndFocus() {
    final initialDraft = ref.read(eventFormProvider).draft;

    _nombreCtrl = TextEditingController(text: initialDraft?.name ?? '');
    _nombreFocus = FocusNode();

    _ubicacionCtrl = TextEditingController(text: initialDraft?.location ?? '');
    _ubicacionFocus = FocusNode();

    _descripcionCtrl = TextEditingController(
      text: initialDraft?.description ?? '',
    );
    _descripcionFocus = FocusNode();

    _time = initialDraft?.time;
  }

  void _syncFromDraft() {
    final draft = ref.read(eventFormProvider).draft;
    if (draft == null) {
      return;
    }

    _updateControllersFromDraft(draft);

    ref.read(eventTeamsProvider(null)).whenData((allTeams) {
      final selectedTeams = allTeams
          .where((team) => draft.teamIds.contains(team.id))
          .toList();
      setState(() {
        _selectedTeams
          ..clear()
          ..addAll(selectedTeams);
      });
    });

    setState(() {
      _principalJudgeId = draft.principalJudgeId;
      _artistryJudgeId = draft.artistryJudgeId;
      _difficultyJudgeId = draft.difficultyJudgeId;
      _executionJudgeId = draft.executionJudgeId;
      _additionalJudgeIds
        ..clear()
        ..addAll(draft.additionalJudgeIds);
    });
  }

  void _updateControllersFromDraft(EventEntity? draft) {
    if (!_nombreFocus.hasFocus) {
      _nombreCtrl.text = draft?.name ?? '';
    }
    if (!_ubicacionFocus.hasFocus) {
      _ubicacionCtrl.text = draft?.location ?? '';
    }
    if (!_descripcionFocus.hasFocus) {
      _descripcionCtrl.text = draft?.description ?? '';
    }

    setState(() {
      _date = draft?.date;
      _category = draft?.category;
      _time = draft?.time;
    });
  }

  void _setupFocusListeners() {
    void onFocusChange() => setState(() {});

    _nombreFocus.addListener(onFocusChange);
    _ubicacionFocus.addListener(onFocusChange);
    _descripcionFocus.addListener(onFocusChange);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _ubicacionCtrl.dispose();
    _descripcionCtrl.dispose();
    _nombreFocus.dispose();
    _ubicacionFocus.dispose();
    _descripcionFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    if (_date == null || _category == null) {
      AeroToast.error(context, message: 'Fecha y categoría son obligatorias');
      return;
    }
    await ref
        .read(eventFormProvider.notifier)
        .submit(
          name: _nombreCtrl.text.trim(),
          location: _ubicacionCtrl.text.trim(),
          date: _date!,
          time: _time,
          category: _category!,
          description: _descripcionCtrl.text.trim(),
          teamIds: _selectedTeams.map((t) => t.id).toList(),
          principalJudgeId: _principalJudgeId!,
          artistryJudgeId: _artistryJudgeId!,
          difficultyJudgeId: _difficultyJudgeId!,
          executionJudgeId: _executionJudgeId!,
          additionalJudgeIds: _additionalJudgeIds,
        );
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _nombreCtrl.clear();
    _ubicacionCtrl.clear();
    _descripcionCtrl.clear();
    setState(() {
      _date = null;
      _time = null;
      _category = null;
      _selectedTeams.clear();
      _principalJudgeId = null;
      _artistryJudgeId = null;
      _difficultyJudgeId = null;
      _executionJudgeId = null;
      _additionalJudgeIds.clear();
    });
  }

  /// Abre la hoja de selección de juez para un rol.
  ///
  /// Lee el proveedor con `ref.read`, nunca con `ref.watch`, porque vive
  /// fuera de build. Si los jueces aún cargan, no abre hoja ni muestra
  /// aviso efímero: el botón disparador ya reporta carga con esqueleto,
  /// que es feedback persistente y honesto. Si fallaron, avisa por
  /// `AeroToast`.
  void _showJudgeSelector(
    JudgeRoleFilter roleFilter,
    String? currentId,
    ValueChanged<String?> onSelected,
  ) {
    ref
        .read(eventJudgesProvider)
        .when(
          loading: () {},
          error: (err, stack) =>
              AeroToast.error(context, message: 'Error al cargar jueces: $err'),
          data: (allJudges) {
            final excludedIds = <String>{
              if (_principalJudgeId != null &&
                  roleFilter != JudgeRoleFilter.principal)
                _principalJudgeId!,
              if (_artistryJudgeId != null &&
                  roleFilter != JudgeRoleFilter.artistry)
                _artistryJudgeId!,
              if (_difficultyJudgeId != null &&
                  roleFilter != JudgeRoleFilter.difficulty)
                _difficultyJudgeId!,
              if (_executionJudgeId != null &&
                  roleFilter != JudgeRoleFilter.execution)
                _executionJudgeId!,
              ..._additionalJudgeIds,
            };

            unawaited(
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (ctx) => JudgeSelectionSheet(
                  allJudges: allJudges,
                  roleFilter: roleFilter,
                  initiallySelectedId: currentId,
                  excludedJudgeIds: excludedIds,
                  onConfirm: onSelected,
                ),
              ),
            );
          },
        );
  }

  /// Pinta el disparador de un rol de juez con su estado de selección.
  ///
  /// Recibe el asíncrono de jueces desde build en vez de vigilarlo aquí,
  /// para que ningún `ref.watch` viva fuera de build.
  Widget _buildJudgeSelector(
    String label,
    JudgeRoleFilter roleFilter,
    String? selectedId,
    ValueChanged<String?> onChanged,
    AsyncValue<List<UserEntity>> judgesAsync,
  ) {
    return judgesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: AeroSkeleton(height: 48),
      ),
      error: (_, _) => Text(
        'Error al cargar',
        style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
      data: (judges) {
        final selectedJudge = selectedId != null
            ? judges.firstWhereOrNull((j) => j.id == selectedId)
            : null;

        return AeroButton(
          label: selectedJudge != null
              ? '${selectedJudge.firstName} ${selectedJudge.lastName}'
              : label,
          onPressed: () =>
              _showJudgeSelector(roleFilter, selectedId, onChanged),
          variant: selectedId != null
              ? AeroButtonVariant.primary
              : AeroButtonVariant.outline,
          fullWidth: true,
          trailingIcon: selectedId != null
              ? Icons.edit
              : Icons.arrow_forward_ios,
        );
      },
    );
  }

  Widget _buildJudgeChip(String label, VoidCallback onRemove) {
    // Primitiva legítima: texto blanco sobre degradado de marca fijo.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.fuchsia, AppColors.coral],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showTeamSelector() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => Consumer(
          builder: (context, ref, child) {
            final teamsAsync = ref.watch(eventTeamsProvider(null));

            return TeamSelectionSheet(
              teamsAsync: teamsAsync,
              initiallySelectedIds: _selectedTeams.map((t) => t.id).toList(),
              onConfirm: (selectedIds) {
                setState(() {
                  _selectedTeams.clear();
                  if (teamsAsync is AsyncData) {
                    _selectedTeams.addAll(
                      teamsAsync.value!.where(
                        (team) => selectedIds.contains(team.id),
                      ),
                    );
                  }
                });
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final formState = ref.watch(eventFormProvider);
    final judgesAsync = ref.watch(eventJudgesProvider);

    ref.listen<EventFormState>(eventFormProvider, (previous, next) {
      if (next.errorMessage != null && previous?.errorMessage == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          // Degradación declarada: AeroToast no provee acción, así que el
          // reintento queda como tocar Crear de nuevo, no como botón del
          // aviso. Añadir acción a la pieza es crear pieza, fuera de F-AD2.
          AeroToast.error(context, message: next.errorMessage!);
        });
      }
    });

    final form = AeroForm(
      formKey: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formState.mode == FormMode.edit ? 'Editar Evento' : 'Nuevo Evento',
            style: AppTextStyles.baseTextTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Complete los datos del evento',
            style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          AeroFormField(
            label: 'Nombre del evento',
            required: true,
            field: AeroInput(
              controller: _nombreCtrl,
              hintText: 'Ej: Campeonato Regional',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Requerido' : null,
              textCapitalization: TextCapitalization.words,
            ),
          ),
          const SizedBox(height: 16),

          AeroFormField(
            label: 'Fecha',
            required: true,
            field: AeroDateField(
              value: _date,
              onChanged: (v) => setState(() => _date = v),
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            ),
          ),
          const SizedBox(height: 16),

          AeroFormField(
            label: 'Hora',
            field: AeroTimeField(
              value: _time,
              onChanged: (v) => setState(() => _time = v),
            ),
          ),
          const SizedBox(height: 16),

          AeroFormField(
            label: 'Ubicación',
            required: true,
            field: AeroInput(
              controller: _ubicacionCtrl,
              hintText: 'Ej: Polideportivo Central',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Requerido' : null,
              textCapitalization: TextCapitalization.words,
            ),
          ),
          const SizedBox(height: 16),

          AeroFormField(
            label: 'Categoría',
            required: true,
            field: AeroSelect<EventCategory>(
              value: _category,
              hint: 'Seleccione la categoría del evento',
              items: const [
                AeroSelectItem(
                  value: EventCategory.universitario,
                  label: 'Universitario',
                ),
                AeroSelectItem(
                  value: EventCategory.regional,
                  label: 'Regional',
                ),
                AeroSelectItem(
                  value: EventCategory.nacional,
                  label: 'Nacional',
                ),
                AeroSelectItem(value: EventCategory.torneo, label: 'Torneo'),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
          ),
          const SizedBox(height: 16),

          AeroFormField(
            label: 'Descripción',
            field: AeroTextarea(
              controller: _descripcionCtrl,
              hintText: 'Descripción del evento (opcional)',
              maxLength: 500,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Text(
                'Jueces obligatorios',
                style: AppTextStyles.baseTextTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '*',
                style: AppTextStyles.baseTextTheme.labelLarge?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildJudgeSelector(
            'Juez Principal',
            JudgeRoleFilter.principal,
            _principalJudgeId,
            (id) => setState(() => _principalJudgeId = id),
            judgesAsync,
          ),
          const SizedBox(height: 12),
          _buildJudgeSelector(
            'Juez de Arte',
            JudgeRoleFilter.artistry,
            _artistryJudgeId,
            (id) => setState(() => _artistryJudgeId = id),
            judgesAsync,
          ),
          const SizedBox(height: 12),
          _buildJudgeSelector(
            'Juez de Dificultad',
            JudgeRoleFilter.difficulty,
            _difficultyJudgeId,
            (id) => setState(() => _difficultyJudgeId = id),
            judgesAsync,
          ),
          const SizedBox(height: 12),
          _buildJudgeSelector(
            'Juez de Ejecución',
            JudgeRoleFilter.execution,
            _executionJudgeId,
            (id) => setState(() => _executionJudgeId = id),
            judgesAsync,
          ),
          const SizedBox(height: 24),

          Text(
            'Jueces adicionales',
            style: AppTextStyles.baseTextTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          judgesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: AeroSkeleton(height: 40),
            ),
            error: (_, _) => Text(
              'Error al cargar jueces',
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: scheme.error,
              ),
            ),
            data: (judges) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AeroSelect<String>(
                  value: null,
                  hint: 'Agregar juez adicional (opcional)',
                  items: judges
                      .where(
                        (j) =>
                            j.id != _principalJudgeId &&
                            j.id != _artistryJudgeId &&
                            j.id != _difficultyJudgeId &&
                            j.id != _executionJudgeId &&
                            !_additionalJudgeIds.contains(j.id),
                      )
                      .map(
                        (j) => AeroSelectItem(
                          value: j.id,
                          label: '${j.firstName} ${j.lastName}',
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id != null && !_additionalJudgeIds.contains(id)) {
                      setState(() => _additionalJudgeIds.add(id));
                    }
                  },
                ),
                if (_additionalJudgeIds.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _additionalJudgeIds.map((id) {
                      final judge = judges.firstWhere(
                        (j) => j.id == id,
                        orElse: () => UserEntity(
                          id: id,
                          username: '',
                          email: '',
                          firstName: 'Desconocido',
                          lastName: '',
                          role: UserRole.viewer,
                          status: 'active',
                        ),
                      );
                      return _buildJudgeChip(
                        '${judge.firstName} ${judge.lastName}',
                        () => setState(
                          () => _additionalJudgeIds.remove(id),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          AeroFormField(
            label: 'Equipos participantes',
            required: true,
            field: AeroButton(
              label: 'Agregar Equipos (${_selectedTeams.length})',
              onPressed: _showTeamSelector,
              variant: AeroButtonVariant.outline,
              fullWidth: true,
            ),
          ),
          if (_selectedTeams.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._selectedTeams.map(
              (team) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    AeroAvatar(fallbackText: team.name, radius: 16),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            style: AppTextStyles.baseTextTheme.bodyLarge,
                          ),
                          Text(
                            team.university,
                            style: AppTextStyles.baseTextTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    AeroButton(
                      icon: const Icon(Icons.close, size: 18),
                      iconOnly: true,
                      variant: AeroButtonVariant.ghost,
                      onPressed: () => setState(
                        () => _selectedTeams.removeWhere(
                          (t) => t.id == team.id,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          AeroButton(
            label: formState.isEditing ? 'Actualizar Evento' : 'Crear Evento',
            onPressed: formState.isLoading ? null : _submit,
            fullWidth: true,
            isLoading: formState.isLoading,
          ),
          const SizedBox(height: 12),
          AeroButton(
            label: 'Limpiar',
            onPressed: formState.isLoading ? null : _clearForm,
            variant: AeroButtonVariant.outline,
            fullWidth: true,
          ),
        ],
      ),
    );

    return AeroFormScaffold(onBack: widget.onCancel, body: form);
  }
}
