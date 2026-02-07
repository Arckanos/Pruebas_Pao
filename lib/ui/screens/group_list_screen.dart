import 'package:flutter/material.dart';
import '../../domain/models/group.dart';
import '../../domain/models/person.dart';
import '../../data/group_repository.dart';
import 'group_detail_screen.dart';
import 'package:uuid/uuid.dart';

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  final GroupRepository _repository = GroupRepository();
  List<Group> _groups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _isLoading = true);
    final groups = await _repository.getAllGroups();
    setState(() {
      _groups = groups;
      _isLoading = false;
    });
  }

  Future<void> _addGroup() async {
    String name = '';
    List<String> memberNames = [];
    final nameController = TextEditingController();
    final memberController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nuevo Grupo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre del grupo'),
                ),
                const SizedBox(height: 16),
                const Text('Integrantes:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...memberNames.map((n) => ListTile(
                  title: Text(n),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      setDialogState(() => memberNames.remove(n));
                    },
                  ),
                )),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: memberController,
                        decoration: const InputDecoration(labelText: 'Nombre de integrante'),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (memberController.text.isNotEmpty) {
                          setDialogState(() {
                            memberNames.add(memberController.text);
                            memberController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && memberNames.isNotEmpty) {
                  name = nameController.text;
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );

    if (name.isNotEmpty) {
      final newGroup = Group(
        id: const Uuid().v4(),
        name: name,
        members: memberNames.map((n) => Person(id: const Uuid().v4(), name: n)).toList(),
      );
      await _repository.saveGroup(newGroup);
      _loadGroups();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Grupos')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _groups.isEmpty
              ? const Center(child: Text('No tienes grupos aún. Crea uno!'))
              : ListView.builder(
                  itemCount: _groups.length,
                  itemBuilder: (context, index) {
                    final group = _groups[index];
                    return ListTile(
                      title: Text(group.name),
                      subtitle: Text('${group.members.length} integrantes'),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => GroupDetailScreen(groupId: group.id)),
                        );
                        _loadGroups();
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Eliminar grupo'),
                              content: const Text('¿Estás seguro de que quieres eliminar este grupo?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await _repository.deleteGroup(group.id);
                            _loadGroups();
                          }
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGroup,
        child: const Icon(Icons.add),
      ),
    );
  }
}
