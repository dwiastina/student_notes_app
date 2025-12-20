import 'package:flutter/material.dart';
import 'note_form_page.dart';
import 'note.dart';
import 'local_storage_service.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool>? onToggleDarkMode;
  const HomePage({super.key, this.isDarkMode = false, this.onToggleDarkMode});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Note> _notes = [];
  Category? _filterCategory;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  IconData _iconForCategory(Category c) {
    switch (c) {
      case Category.kuliah:
        return Icons.school;
      case Category.organisasi:
        return Icons.group;
      case Category.pribadi:
        return Icons.person;
      case Category.lain:
        return Icons.note;
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  Future<void> _loadNotes() async {
    final loaded = await LocalStorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes.clear();
      _notes.addAll(loaded);
    });
  }

  Future<void> _addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const NoteFormPage()),
    );

    if (!mounted) return;
    if (result != null) {
      setState(() {
        _notes.add(result);
      });
      await LocalStorageService.saveNotes(_notes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan berhasil ditambahkan')),
      );
    }
  }

  Future<void> _editNote(int index) async {
    final current = _notes[index];
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormPage(existingNote: current),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _notes[index] = result;
      });
      await LocalStorageService.saveNotes(_notes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan berhasil diperbarui')),
      );
    }
  }

  void _deleteNote(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // batal
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _notes.removeAt(index);
              });
              Navigator.pop(context);
              await LocalStorageService.saveNotes(_notes);
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Notes'),
        actions: [
          if (widget.onToggleDarkMode != null)
            IconButton(
              icon: Icon(
                widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              ),
              onPressed: () => widget.onToggleDarkMode!(!widget.isDarkMode),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text('Filter:'),
                const SizedBox(width: 8),
                DropdownButton<Category?>(
                  value: _filterCategory,
                  items: [null, ...Category.values]
                      .map(
                        (c) => DropdownMenuItem<Category?>(
                          value: c,
                          child: Text(
                            c == null ? 'All' : c.toString().split('.').last,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _filterCategory = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: _notes.isEmpty
                ? const Center(
                    child: Text(
                      'No notes yet. Press + to add.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _notes
                        .where(
                          (n) => _filterCategory == null
                              ? true
                              : n.category == _filterCategory,
                        )
                        .length,
                    itemBuilder: (context, index) {
                      final filtered = _notes
                          .where(
                            (n) => _filterCategory == null
                                ? true
                                : n.category == _filterCategory,
                          )
                          .toList();
                      final note = filtered[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: Icon(_iconForCategory(note.category)),
                          title: Text(note.title),
                          subtitle: Text(
                            '${note.content}\n${_formatDate(note.createdAt)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          onTap: () => _editNote(_notes.indexOf(note)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteNote(_notes.indexOf(note)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNote,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
