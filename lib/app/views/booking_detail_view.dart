import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/booking_detail_controller.dart';
import '../models/booking.dart';
import '../routes/app_routes.dart';
import '../utils/formatters.dart';
import 'widgets/status_badge.dart';

/// Halaman detail booking konsultasi dosen yang menampilkan seluruh kolom dan aksi sesuai status.
class BookingDetailView extends GetView<BookingDetailController> {
  const BookingDetailView({super.key});

  Future<void> _confirmCancel() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Batalkan Booking?'),
        content: const Text(
          'Status booking akan diubah menjadi batal sehingga slot dapat dipesan kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.cancelCurrentBooking();
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Booking?'),
        content: const Text(
          'Data booking ini akan dihapus permanen dan tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteCurrentBooking();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Booking'),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.booking.value == null) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Memuat detail booking...'),
              ],
            ),
          );
        }

        final booking = controller.booking.value;
        if (booking == null) {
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
                    controller.errorMessage.value.isNotEmpty
                        ? controller.errorMessage.value
                        : 'Data booking tidak ditemukan',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: controller.fetchDetail,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final isActionLoading = controller.isActionLoading.value;

        return RefreshIndicator(
          onRefresh: controller.fetchDetail,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailCard(booking: booking),
                const SizedBox(height: 16),
                _ActionSection(
                  booking: booking,
                  isActionLoading: isActionLoading,
                  onEdit: () => Get.toNamed(
                    Routes.bookingEditPath(booking.id),
                    arguments: booking,
                  ),
                  onCancel: _confirmCancel,
                  onDelete: () => _confirmDelete(context),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dosenNama = booking.dosen?.nama.isNotEmpty == true
        ? booking.dosen!.nama
        : 'Dosen #${booking.dosenId}';

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Booking #${booking.id}',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                StatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              booking.topik,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 28),
            _InfoRow(
              icon: Icons.person_outline,
              label: 'Dosen',
              value: dosenNama,
            ),
            if (booking.dosen?.kode.isNotEmpty == true)
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Kode Dosen',
                value: booking.dosen!.kode,
              ),
            if (booking.dosen?.bidang.isNotEmpty == true)
              _InfoRow(
                icon: Icons.school_outlined,
                label: 'Bidang',
                value: booking.dosen!.bidang,
              ),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal',
              value: Formatters.formatTanggal(booking.tanggal),
            ),
            _InfoRow(
              icon: Icons.access_time,
              label: 'Sesi',
              value: '${booking.sesi} WIB',
            ),
            _InfoRow(
              icon: Icons.info_outline,
              label: 'Status',
              value: Formatters.formatStatus(booking.status),
            ),
            _InfoRow(
              icon: Icons.event_available_outlined,
              label: 'Dibuat Pada',
              value: Formatters.formatTanggalWaktu(booking.createdAt),
            ),
            if (booking.userId.isNotEmpty)
              _InfoRow(
                icon: Icons.fingerprint,
                label: 'ID Mahasiswa',
                value: booking.userId,
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  const _ActionSection({
    required this.booking,
    required this.isActionLoading,
    required this.onEdit,
    required this.onCancel,
    required this.onDelete,
  });

  final Booking booking;
  final bool isActionLoading;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!booking.dapatDiubah && !booking.dapatDihapus) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Booking dengan status ${Formatters.formatStatus(booking.status).toLowerCase()} tidak dapat diubah atau dihapus.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (booking.dapatDiubah) ...[
          FilledButton.icon(
            onPressed: isActionLoading ? null : onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Ubah Booking'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: isActionLoading ? null : onCancel,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Batalkan Booking'),
          ),
          const SizedBox(height: 10),
        ],
        if (booking.dapatDihapus)
          OutlinedButton.icon(
            onPressed: isActionLoading ? null : onDelete,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus Booking'),
          ),
      ],
    );
  }
}
