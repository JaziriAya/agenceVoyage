import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'reservation.dart';
import 'ajout_voyage.dart';   // 👈 IMPORTANT

class ListeVoyage extends StatefulWidget {
  const ListeVoyage({super.key});

  @override
  State<ListeVoyage> createState() => _ListeVoyageState();
}

class _ListeVoyageState extends State<ListeVoyage> {
  List voyages = [];
  bool loading = true;

  Future<void> fetchVoyages() async {
    try {
      final response = await http.get(
        Uri.parse("http://10.219.99.100/agence_voyage/get_voyages.php"), // ✅ IP correcte
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          voyages = data["voyages"] ?? [];
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      print("Erreur API : $e");
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchVoyages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ✅ APPBAR AVEC BOUTON ADMIN
      appBar: AppBar(
        title: const Text("Voyages disponibles"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Ajouter voyage (Admin)",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjoutVoyagePage(),
                ),
              );
            },
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: voyages.length,
              itemBuilder: (context, index) {
                final v = voyages[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 3,
                  child: ListTile(

                    // ✅ IMAGE AVEC DEBUG
                    leading: Image.network(
                      v["image"],
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print("Erreur image : $error");
                        return const Icon(Icons.image_not_supported, size: 50);
                      },
                    ),

                    title: Text(
                      v["titre"],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "${v["prix"]} TND\n${v["destination"]}",
                      style: const TextStyle(color: Colors.grey),
                    ),

                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReservationPage(voyage: v),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
