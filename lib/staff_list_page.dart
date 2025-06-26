import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'staff_creation_page.dart';
import 'edit_staff_page.dart';

class StaffListPage extends StatefulWidget {
  const StaffListPage({super.key});

  @override
  State<StaffListPage> createState() => _StaffListPageState();
}

class _StaffListPageState extends State<StaffListPage> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<DocumentSnapshot> _staffDocs = [];
  final CollectionReference staffCollection = FirebaseFirestore.instance.collection('staff');

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    final snapshot = await staffCollection.orderBy('createdAt', descending: true).get();
    setState(() {
      _staffDocs = snapshot.docs;
    });
    for (int i = 0; i < _staffDocs.length; i++) {
      _listKey.currentState?.insertItem(i);
    }
  }

  Future<void> _deleteStaff(int index) async {
    final doc = _staffDocs[index];
    await doc.reference.delete();

    _listKey.currentState?.removeItem(
      index,
      (context, animation) => _buildItem(doc, index, animation),
      duration: const Duration(milliseconds: 500),
    );

    setState(() {
      _staffDocs.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Staff deleted')),
    );
  }

  Widget _buildItem(DocumentSnapshot doc, int index, Animation<double> animation) {
    final data = doc.data()! as Map<String, dynamic>;

    return SizeTransition(
      sizeFactor: animation,
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: CircleAvatar(
            backgroundColor: Colors.teal.shade100,
            child: const Icon(Icons.person, color: Colors.teal),
          ),
          title: Text(
            data['name'],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('ID: ${data['id']} • Age: ${data['age']}'),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditStaffPage(docId: doc.id, data: data),
                    ),
                  ).then((_) => _reloadStaffList());
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteStaff(index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reloadStaffList() async {
    final snapshot = await staffCollection.orderBy('createdAt', descending: true).get();

    if (_listKey.currentState != null) {
      for (int i = _staffDocs.length - 1; i >= 0; i--) {
        _listKey.currentState!.removeItem(
          i,
          (context, animation) => Container(),
          duration: Duration.zero,
        );
      }
    }

    setState(() {
      _staffDocs = snapshot.docs;
    });

    for (int i = 0; i < _staffDocs.length; i++) {
      _listKey.currentState?.insertItem(i, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff List'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        automaticallyImplyLeading: false,
      ),
      body: _staffDocs.isEmpty
          ? const Center(child: Text('No staff added yet.'))
          : AnimatedList(
              key: _listKey,
              initialItemCount: _staffDocs.length,
              itemBuilder: (context, index, animation) {
                return _buildItem(_staffDocs[index], index, animation);
              },
            ),
      floatingActionButton: ElevatedButton.icon(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StaffCreationPage()),
          ).then((_) => _reloadStaffList());
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Staff"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
