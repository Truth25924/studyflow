import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/resource_provider.dart';
import 'add_resource_screen.dart';
import 'resource_detail_screen.dart';


class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ResourceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.blue.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Resources', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddResourceScreen())),
        backgroundColor: isDark ? Colors.blueAccent : Colors.blue,
        foregroundColor: Colors.white,
        elevation: 8,
        child: const Icon(Icons.add, size: 28),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: prov.items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.library_books,
                        size: 80,
                        color: isDark ? Colors.white38 : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No study resources yet.\nTap + to add your first resource!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: isDark ? Colors.white70 : Colors.black54,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: prov.items.length,
                  itemBuilder: (ctx, i) {
                    final r = prov.items[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        elevation: 8,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [Colors.grey.shade800, Colors.grey.shade700]
                                  : [Colors.white, Colors.blue.shade50],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              backgroundColor: isDark ? Colors.blueAccent : Colors.blue,
                              foregroundColor: Colors.white,
                              child: const Icon(Icons.book),
                            ),
                            title: Text(
                              r.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                r.subject.isEmpty ? r.description : '${r.subject} • ${r.description}',
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.black54,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                                size: 28,
                              ),
                              onPressed: () => prov.remove(r.id),
                            ),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResourceDetailScreen(item: r))),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}