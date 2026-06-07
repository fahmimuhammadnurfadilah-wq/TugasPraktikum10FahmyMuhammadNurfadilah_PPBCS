import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddDonasiScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  final String? docId;

  const AddDonasiScreen({super.key, this.existingData, this.docId});

  @override
  State<AddDonasiScreen> createState() => _AddDonasiScreenState();
}

class _AddDonasiScreenState extends State<AddDonasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;

  final _namaController = TextEditingController();
  final _nomorHpController = TextEditingController();
  final _nominalController = TextEditingController();
  final _catatanController = TextEditingController();

  String _jenisHewan = 'Sapi';
  int _jumlah = 1;
  String _statusPembayaran = 'Belum Bayar';
  bool _isLoading = false;

  final List<String> _hewanOptions = ['Sapi', 'Kambing'];
  final List<String> _statusOptions = ['Lunas', 'DP', 'Belum Bayar'];

  bool get _isEdit => widget.docId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit && widget.existingData != null) {
      final d = widget.existingData!;
      _namaController.text = d['nama_donatur'] ?? '';
      _nomorHpController.text = d['nomor_hp'] ?? '';
      _nominalController.text = (d['nominal'] ?? 0).toString();
      _catatanController.text = d['catatan'] ?? '';
      _jenisHewan = d['jenis_hewan'] ?? 'Sapi';
      _jumlah = d['jumlah'] ?? 1;
      _statusPembayaran = d['status_pembayaran'] ?? 'Belum Bayar';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nomorHpController.dispose();
    _nominalController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;

    final data = {
      'nama_donatur': _namaController.text.trim(),
      'nomor_hp': _nomorHpController.text.trim(),
      'jenis_hewan': _jenisHewan,
      'jumlah': _jumlah,
      'nominal': int.tryParse(_nominalController.text.replaceAll('.', '')) ?? 0,
      'status_pembayaran': _statusPembayaran,
      'catatan': _catatanController.text.trim(),
      'userId': user?.uid,
      'userEmail': user?.email,
      'updatedAt': Timestamp.now(),
    };

    try {
      if (_isEdit) {
        await _firestore
            .collection('donasi_qurban')
            .doc(widget.docId)
            .update(data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data berhasil diperbarui!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        data['createdAt'] = Timestamp.now();
        await _firestore.collection('donasi_qurban').add(data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data donasi berhasil disimpan!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: Text(
          _isEdit ? 'Edit Data Donasi' : 'Tambah Donatur Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(title: '👤 Data Donatur'),
              const SizedBox(height: 12),

              // Nama Donatur
              TextFormField(
                controller: _namaController,
                decoration: _inputDecoration(
                  label: 'Nama Lengkap Donatur',
                  icon: Icons.person_outline,
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),

              // Nomor HP
              TextFormField(
                controller: _nomorHpController,
                decoration: _inputDecoration(
                  label: 'Nomor HP / WhatsApp',
                  icon: Icons.phone_outlined,
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.isEmpty)
                    return 'Nomor HP tidak boleh kosong';
                  if (v.length < 10) return 'Nomor HP tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _SectionHeader(title: '🐄 Data Hewan Qurban'),
              const SizedBox(height: 12),

              // Jenis Hewan
              DropdownButtonFormField<String>(
                value: _jenisHewan,
                decoration: _inputDecoration(
                  label: 'Jenis Hewan',
                  icon: Icons.pets_outlined,
                ),
                items: _hewanOptions
                    .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (v) => setState(() => _jenisHewan = v!),
              ),
              const SizedBox(height: 12),

              // Jumlah
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Jumlah Hewan',
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[400]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (_jumlah > 1) {
                              setState(() => _jumlah--);
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '$_jumlah',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setState(() => _jumlah++),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _SectionHeader(title: '💰 Data Pembayaran'),
              const SizedBox(height: 12),

              // Nominal
              TextFormField(
                controller: _nominalController,
                decoration: _inputDecoration(
                  label: 'Nominal Donasi (Rp)',
                  icon: Icons.attach_money,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => v == null || v.isEmpty
                    ? 'Nominal tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 12),

              // Status Pembayaran
              DropdownButtonFormField<String>(
                value: _statusPembayaran,
                decoration: _inputDecoration(
                  label: 'Status Pembayaran',
                  icon: Icons.payment_outlined,
                ),
                items: _statusOptions
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _statusPembayaran = v!),
              ),
              const SizedBox(height: 20),

              _SectionHeader(title: '📝 Catatan Tambahan'),
              const SizedBox(height: 12),

              // Catatan
              TextFormField(
                controller: _catatanController,
                decoration: _inputDecoration(
                  label: 'Catatan (opsional)',
                  icon: Icons.note_outlined,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 28),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isLoading ? null : _simpanData,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(_isEdit ? Icons.save : Icons.volunteer_activism),
                  label: Text(
                    _isEdit ? 'Simpan Perubahan' : 'Simpan Data Donasi',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1B5E20),
      ),
    );
  }
}
