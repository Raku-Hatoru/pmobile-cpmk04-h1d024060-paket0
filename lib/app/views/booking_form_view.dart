import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/booking_form_controller.dart';
import '../models/booking.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

/// Halaman form tambah dan ubah booking konsultasi dosen.
class BookingFormView extends StatefulWidget {
  const BookingFormView({super.key});

  @override
  State<BookingFormView> createState() => _BookingFormViewState();
}

class _BookingFormViewState extends State<BookingFormView> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _pickDate(
    BookingFormController controller,
    FormFieldState<DateTime> field,
  ) async {
    final firstDate = Formatters.wibToday();
    final lastDate = firstDate.add(const Duration(days: 365));
    var initialDate = controller.selectedTanggal.value ?? firstDate;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }
    initialDate = Formatters.nearestWeekday(initialDate);
    if (initialDate.isAfter(lastDate)) {
      initialDate = Formatters.nearestWeekday(firstDate);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Pilih Tanggal Konsultasi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      // Hanya hari kerja Senin sampai Jumat yang dapat dipilih.
      selectableDayPredicate: (day) =>
          day.weekday >= DateTime.monday && day.weekday <= DateTime.friday,
    );

    if (picked != null) {
      controller.setTanggal(picked);
      field.didChange(picked);
    }
  }

  Future<void> _submit(BookingFormController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await controller.submit();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BookingFormController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isEditMode ? 'Ubah Booking' : 'Tambah Booking',
        ),
      ),
      body: Obx(() {
        if (controller.isLoadingInit.value) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Memuat data form...'),
              ],
            ),
          );
        }

        if (controller.initErrorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 52,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.initErrorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: controller.loadInitialData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final existing = controller.existingBooking.value;
        if (controller.isEditMode && !(existing?.dapatDiubah ?? false)) {
          final statusText =
              Formatters.formatStatus(existing?.status ?? '').toLowerCase();
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Booking Tidak Dapat Diubah',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Booking dengan status $statusText tidak dapat diubah. Hanya booking berstatus menunggu yang boleh diedit.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final colorScheme = Theme.of(context).colorScheme;
        final selectedDosenId = controller.selectedDosenId.value;
        final hasSelectedDosen = controller.dosenList.any(
          (d) => d.id == selectedDosenId,
        );

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Obx(() {
                        final errorMsg = controller.submitErrorMessage.value;
                        if (errorMsg.isEmpty) return const SizedBox.shrink();
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  errorMsg,
                                  style: TextStyle(
                                    color: colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      DropdownButtonFormField<int>(
                        initialValue:
                            hasSelectedDosen ? selectedDosenId : null,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Dosen',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        hint: const Text('Pilih dosen pembimbing'),
                        items: controller.dosenList
                            .map(
                              (dosen) => DropdownMenuItem<int>(
                                value: dosen.id,
                                child: Text(
                                  '${dosen.nama} (${dosen.kode})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: controller.setDosen,
                        validator: (_) =>
                            Validators.dosen(controller.selectedDosen),
                      ),
                      const SizedBox(height: 16),
                      FormField<DateTime>(
                        initialValue: controller.selectedTanggal.value,
                        validator: (_) =>
                            Validators.tanggal(controller.selectedTanggal.value),
                        builder: (field) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(4),
                            onTap: () => _pickDate(controller, field),
                            child: Obx(() {
                              final tanggal = controller.selectedTanggal.value;
                              return InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Tanggal Konsultasi',
                                  prefixIcon: const Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                  border: const OutlineInputBorder(),
                                  helperText: 'Khusus hari kerja (Senin–Jumat)',
                                  errorText: field.errorText,
                                ),
                                child: Text(
                                  tanggal != null
                                      ? Formatters.formatTanggal(tanggal)
                                      : 'Pilih tanggal konsultasi',
                                  style: TextStyle(
                                    color: tanggal != null
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      FormField<String>(
                        initialValue: controller.selectedSesi.value,
                        validator: (_) =>
                            Validators.sesi(controller.selectedSesi.value),
                        builder: (field) {
                          return InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Sesi Konsultasi',
                              border: const OutlineInputBorder(),
                              errorText: field.errorText,
                            ),
                            child: Obx(() {
                              final currentSesi = controller.selectedSesi.value;
                              final occupied = controller.sesiTerisi.toSet();
                              final isLoadingSesi =
                                  controller.isLoadingSesi.value;
                              final sesiError =
                                  controller.sesiErrorMessage.value;
                              final readyToPick =
                                  controller.selectedDosenId.value != null &&
                                      controller.selectedTanggal.value != null;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!readyToPick)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        'Pilih dosen dan tanggal untuk melihat sesi yang tersedia.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  if (isLoadingSesi)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Memeriksa ketersediaan sesi...',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (sesiError.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              sesiError,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: colorScheme.error,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed:
                                                controller.loadSesiTerisi,
                                            child: const Text('Muat Ulang'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: BookingConstants.sesiTersedia
                                        .map((sesi) {
                                      final isOccupied =
                                          occupied.contains(sesi);
                                      return ChoiceChip(
                                        label: Text(
                                          isOccupied
                                              ? '$sesi WIB (Terisi)'
                                              : '$sesi WIB',
                                        ),
                                        selected:
                                            !isOccupied && currentSesi == sesi,
                                        onSelected:
                                            (isOccupied || isLoadingSesi)
                                                ? null
                                                : (selected) {
                                                    if (!selected) return;
                                                    controller.setSesi(sesi);
                                                    field.didChange(sesi);
                                                  },
                                      );
                                    }).toList(),
                                  ),
                                ],
                              );
                            }),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: controller.topikController,
                        minLines: 2,
                        maxLines: 3,
                        maxLength: 100,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Topik Konsultasi',
                          hintText:
                              'Contoh: Bimbingan bab 2 metodologi penelitian',
                          helperText: 'Minimal 5 karakter, maksimal 100 karakter',
                          prefixIcon: Icon(Icons.topic_outlined),
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: Validators.topik,
                        onChanged: (_) => controller.clearSubmitError(),
                      ),
                      const SizedBox(height: 24),
                      Obx(
                        () => FilledButton.icon(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : () => _submit(controller),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: controller.isSubmitting.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            controller.isEditMode
                                ? 'Simpan Perubahan'
                                : 'Simpan Booking',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
