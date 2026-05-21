import 'package:flutter/material.dart';
import '../../models/nilai.dart';
import '../../service/akademik_service.dart';

class NilaiPage extends StatefulWidget {
  const NilaiPage({super.key});

  @override
  State<NilaiPage> createState() => _NilaiPageState();
}

class _NilaiPageState extends State<NilaiPage> {
  final nimC = TextEditingController();
  final kelasC = TextEditingController();
  final angkaC = TextEditingController();
  final hurufC = TextEditingController();

  void tambah() {
    if (nimC.text.isEmpty || kelasC.text.isEmpty) return;

    setState(() {
      AkademikService.listNilai.add(
        Nilai(
          nim: nimC.text,
          idKelas: kelasC.text,
          nilaiAngka: double.tryParse(angkaC.text),
          nilaiHuruf: hurufC.text,
        ),
      );
    });

    nimC.clear();
    kelasC.clear();
    angkaC.clear();
    hurufC.clear();
  }

  void hapus(int index) {
    setState(() {
      AkademikService.listNilai.removeAt(index);
    });
  }

  void edit(int index) {
    final nilai = AkademikService.listNilai[index];

    nimC.text = nilai.nim;
    kelasC.text = nilai.idKelas;
    angkaC.text = nilai.nilaiAngka?.toString() ?? '';
    hurufC.text = nilai.nilaiHuruf ?? '';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Nilai'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nimC, decoration: const InputDecoration(labelText: 'NIM')),
            TextField(controller: kelasC, decoration: const InputDecoration(labelText: 'ID Kelas')),
            TextField(controller: angkaC, decoration: const InputDecoration(labelText: 'Nilai Angka')),
            TextField(controller: hurufC, decoration: const InputDecoration(labelText: 'Nilai Huruf')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              clearForm();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                AkademikService.listNilai[index] = Nilai(
                  nim: nimC.text,
                  idKelas: kelasC.text,
                  nilaiAngka: double.tryParse(angkaC.text),
                  nilaiHuruf: hurufC.text,
                );
              });

              clearForm();
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void clearForm() {
    nimC.clear();
    kelasC.clear();
    angkaC.clear();
    hurufC.clear();
  }

  @override
  Widget build(BuildContext context) {
    final data = AkademikService.listNilai;

    return Scaffold(
      backgroundColor: const Color(0xFFF3EFFF),
      appBar: AppBar(
        title: const Text('Manajemen Nilai'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nimC, decoration: const InputDecoration(labelText: 'NIM', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: kelasC, decoration: const InputDecoration(labelText: 'ID Kelas', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: angkaC, decoration: const InputDecoration(labelText: 'Nilai Angka', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: hurufC, decoration: const InputDecoration(labelText: 'Nilai Huruf', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: tambah, child: const Text('Tambah Nilai')),
            const SizedBox(height: 20),
            Expanded(
              child: data.isEmpty
                  ? const Center(child: Text('Belum ada data nilai'))
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (_, i) {
                        final n = data[i];

                        return Card(
                          child: ListTile(
                            title: Text('NIM: ${n.nim}'),
                            subtitle: Text(
                              'Kelas: ${n.idKelas} | ${n.nilaiHuruf ?? '-'} (${n.nilaiAngka ?? '-'})',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(onPressed: () => edit(i), icon: const Icon(Icons.edit)),
                                IconButton(onPressed: () => hapus(i), icon: const Icon(Icons.delete)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}