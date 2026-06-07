import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_donasi_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatCurrency(dynamic jumlah) {
    return 'Rp ${jumlah.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Lunas':
        return Colors.green;
      case 'DP':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Text(
          '🕌 Donasi Qurban',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header info user
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF1B5E20),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${user?.email?.split('@')[0] ?? 'Admin'} 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daftar donatur qurban tahun ini',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                // Summary cards
                StreamBuilder<QuerySnapshot>(
                  stream: firestore
                      .collection('donasi_qurban')
                      .where('userId', isEqualTo: user?.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final docs = snapshot.data?.docs ?? [];
                    final total = docs.length;
                    final lunas = docs
                        .where((d) => (d['status_pembayaran'] ?? '') == 'Lunas')
                        .length;
                    final sapi = docs
                        .where((d) => (d['jenis_hewan'] ?? '') == 'Sapi')
                        .length;
                    final kambing = docs
                        .where((d) => (d['jenis_hewan'] ?? '') == 'Kambing')
                        .length;

                    return Row(
                      children: [
                        _SummaryCard(
                          label: 'Total',
                          value: '$total',
                          icon: Icons.people,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          label: 'Lunas',
                          value: '$lunas',
                          icon: Icons.check_circle,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          label: 'Sapi',
                          value: '$sapi',
                          icon: Icons.set_meal,
                        ),
                        const SizedBox(width: 8),
                        _SummaryCard(
                          label: 'Kambing',
                          value: '$kambing',
                          icon: Icons.pets,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // List donasi
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('donasi_qurban')
                  .where('userId', isEqualTo: user?.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada data donasi.\nTambah donatur dengan tombol + di bawah.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final docId = docs[index].id;
                    final tanggal = (data['createdAt'] as Timestamp?)?.toDate();
                    final tglStr = tanggal != null
                        ? '${tanggal.day}/${tanggal.month}/${tanggal.year}'
                        : '-';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: data['jenis_hewan'] == 'Sapi'
                              ? Colors.brown[100]
                              : Colors.green[100],
                          child: Text(
                            data['jenis_hewan'] == 'Sapi' ? '🐄' : '🐐',
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        title: Text(
                          data['nama_donatur'] ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${data['jenis_hewan']} • ${data['jumlah']} ekor',
                            ),
                            Text(
                              '${_formatCurrency(data['nominal'] ?? 0)} • $tglStr',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if ((data['catatan'] ?? '').isNotEmpty)
                              Text(
                                data['catatan'],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor(
                                  data['status_pembayaran'] ?? '',
                                ).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                data['status_pembayaran'] ?? '-',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _statusColor(
                                    data['status_pembayaran'] ?? '',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () =>
                                  _confirmDelete(context, firestore, docId),
                              child: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddDonasiScreen(
                                existingData: data,
                                docId: docId,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDonasiScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Donatur'),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    FirebaseFirestore firestore,
    String docId,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data?'),
        content: const Text('Data donasi ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              firestore.collection('donasi_qurban').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
