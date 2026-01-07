import 'package:flutter/material.dart';
import '../models/food_model.dart';
import '../services/data_store.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  final Future<List<FoodItem>> futureFoods;
  const HomeScreen({super.key, required this.futureFoods});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Viet Food", style: TextStyle(fontWeight: FontWeight.bold, color: Color.fromARGB(255, 18, 213, 44))),
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: futureFoods,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          } else if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Không có dữ liệu"));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network("https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=2080&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D", height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
                // const SizedBox(height: 20),
                // const Text("Danh mục phổ biến", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                // const SizedBox(height: 10),
                // SizedBox(
                //   height: 40,
                //   child: ListView(
                //     scrollDirection: Axis.horizontal,
                //     children: ["Tất cả", "Cơm", "Món nước", "Lẩu", "Salad", "Khai vị"].map((e) => Padding(
                //       padding: const EdgeInsets.only(right: 10),
                //       child: Chip(label: Text(e), backgroundColor: Colors.green[50]),
                //     )).toList(),
                //   ),
                // ),
                const SizedBox(height: 20),
                const Text("Thực đơn hôm nay", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: AppData.foodList.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.70, crossAxisSpacing: 15, mainAxisSpacing: 15
                  ),
                  itemBuilder: (context, index) {
                    final item = AppData.foodList[index];
                    return ProductCard(item: item);
                  },
                )
              ],
            ),
          );
        },
      ),
    );
  }
}