import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:pmobile_cpmk04_h1d024060_paket0/app/utils/error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('ErrorMapper.map', () {
    test('memetakan kode PostgrestException sesuai aturan', () {
      expect(
        ErrorMapper.map(const PostgrestException(message: 'dup', code: '23505')),
        'Sesi sudah dipesan mahasiswa lain',
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'chk', code: '23514')),
        'Data tidak memenuhi aturan. Periksa tanggal, sesi, dan topik',
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'fk', code: '23503')),
        'Dosen tidak ditemukan',
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'rls', code: '42501')),
        'Kamu tidak berhak melakukan aksi ini',
      );
      expect(
        ErrorMapper.map(
          const PostgrestException(
            message: 'Tanggal booking tidak boleh di masa lalu',
            code: 'P0001',
          ),
        ),
        'Tanggal booking tidak boleh di masa lalu',
      );
    });

    test('memetakan AuthException untuk kredensial, duplikat, dan password lemah',
        () {
      expect(
        ErrorMapper.map(
          const AuthException(
            'Invalid login credentials',
            code: 'invalid_credentials',
          ),
        ),
        'Email atau password salah',
      );
      expect(
        ErrorMapper.map(
          const AuthException(
            'User already registered',
            code: 'user_already_exists',
          ),
        ),
        'Email sudah terdaftar',
      );
      expect(
        ErrorMapper.map(
          AuthWeakPasswordException(
            message: 'Password should be at least 6 characters',
            statusCode: '422',
            reasons: const ['length'],
          ),
        ),
        'Password minimal 6 karakter',
      );
      expect(
        ErrorMapper.map(AuthRetryableFetchException(message: 'Socket error')),
        'Tidak ada koneksi internet. Coba lagi',
      );
    });

    test('memetakan error jaringan dan error tak dikenal', () {
      expect(
        ErrorMapper.map(const SocketException('offline')),
        'Tidak ada koneksi internet. Coba lagi',
      );
      expect(
        ErrorMapper.map(ClientException('connection failed')),
        'Tidak ada koneksi internet. Coba lagi',
      );
      expect(
        ErrorMapper.map(TimeoutException('timeout')),
        'Tidak ada koneksi internet. Coba lagi',
      );
      expect(
        ErrorMapper.map(Exception('unknown')),
        'Terjadi kesalahan. Coba lagi',
      );
    });
  });
}
