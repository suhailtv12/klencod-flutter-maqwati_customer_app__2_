import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: state.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            if (state.settings.logoUrl.trim().isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  state.settings.logoUrl.trim(),
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.eco_rounded),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.settings.appName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  state.settings.tagline,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: state.initializeData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: state.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: state.isLoading
          ? Center(child: CircularProgressIndicator(color: state.primaryColor))
          : RefreshIndicator(
              onRefresh: state.initializeData,
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  if (state.settings.announcementText.trim().isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: state.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.campaign_rounded, color: state.primaryColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.settings.announcementText,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (state.settings.heroBannerUrl.trim().isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        state.settings.heroBannerUrl.trim(),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final cat = state.categories[i];
                        final selected = cat == state.selectedCategory;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          selectedColor: state.primaryColor,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => state.setCategory(cat),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (state.filteredProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          'لا توجد أصناف متوفرة حالياً في هذا القسم',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    )
                  else
                    ...state.filteredProducts.map((p) => Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFE5EAE7)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: CircleAvatar(
                              backgroundColor: state.primaryColor.withOpacity(0.12),
                              child: Icon(Icons.eco_rounded, color: state.primaryColor),
                            ),
                            title: Text(
                              p.name,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(
                              '${p.category} • ${p.origin}
${p.price.toStringAsFixed(0)} ريال',
                            ),
                            isThreeLine: true,
                            trailing: ElevatedButton(
                              onPressed: () {
                                state.addToCart(p);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تمت إضافة ${p.name} للسلة'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: state.primaryColor,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: state.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('إضافة'),
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}
