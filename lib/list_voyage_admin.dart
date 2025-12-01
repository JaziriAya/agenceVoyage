import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'ajout_voyage.dart';

class ListeVoyageAdmin extends StatefulWidget {
  const ListeVoyageAdmin({super.key});

  @override
  State<ListeVoyageAdmin> createState() => _ListeVoyageAdminState();
}

class _ListeVoyageAdminState extends State<ListeVoyageAdmin> {
  List voyages = [];
  bool loading = true;

  Future<void> fetchVoyages() async {
    try {
      final response = await http.get(
        Uri.parse("http://10.219.99.100/agence_voyage/get_voyages.php"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          voyages = data["voyages"] ?? [];
          loading = false;
        });
      } else {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors du chargement des voyages")),
        );
      }
    } catch (e) {
      print("Erreur API : $e");
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de connexion: $e")),
      );
    }
  }

  // Fonction pour supprimer un voyage
  Future<void> supprimerVoyage(int id, String titre) async {
    try {
      final response = await http.post(
        Uri.parse("http://10.219.99.100/agence_voyage/delete_voyage.php"),
        body: {'id': id.toString()},
      );

      final result = json.decode(response.body);

      if (response.statusCode == 200 && result["success"]) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Voyage supprimé avec succès ")),
        );
        // Rafraîchir la liste
        fetchVoyages();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Erreur lors de la suppression ")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  // Fonction pour modifier un voyage
  void modifierVoyage(Map<String, dynamic> voyage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AjoutVoyagePage(voyage: voyage),
      ),
    ).then((_) {
      // Rafraîchir la liste après retour de la modification
      fetchVoyages();
    });
  }

  // Boîte de dialogue de confirmation pour la suppression
  void showDeleteConfirmation(int id, String titre) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirmer la suppression"),
          content: Text("Êtes-vous sûr de vouloir supprimer le voyage \"$titre\" ? Cette action est irréversible."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Annuler"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                supprimerVoyage(id, titre);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Supprimer"),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchVoyages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Administration - Voyages"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Ajouter un voyage",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjoutVoyagePage(),
                ),
              ).then((_) => fetchVoyages());
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Rafraîchir",
            onPressed: fetchVoyages,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : voyages.isEmpty
              ? const Center(
                  child: Text(
                    "Aucun voyage disponible",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchVoyages,
                  child: ListView.builder(
                    itemCount: voyages.length,
                    itemBuilder: (context, index) {
                      final voyage = voyages[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        elevation: 2,
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              "http://10.219.99.100/agence_voyage/${voyage["image"]}",
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image, color: Colors.grey),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            voyage["titre"],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${voyage["prix"]} TND", style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text("📍 ${voyage["destination"]}"),
                              Text("📅 ${voyage["date_depart"]} - ${voyage["date_retour"]}"),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              if (value == 'modifier') {
                                modifierVoyage(voyage);
                              } else if (value == 'supprimer') {
                                showDeleteConfirmation(voyage["id"], voyage["titre"]);
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem<String>(
                                value: 'modifier',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.blue, size: 20),
                                    SizedBox(width: 8),
                                    Text('Modifier'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem<String>(
                                value: 'supprimer',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red, size: 20),
                                    SizedBox(width: 8),
                                    Text('Supprimer'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            // Optionnel: Afficher les détails du voyage
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(voyage["titre"]),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.network(
                                        "http://10.219.99.100/agence_voyage/${voyage["image"]}",
                                        height: 150,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            height: 150,
                                            color: Colors.grey[300],
                                            child: const Center(child: Icon(Icons.image, size: 50)),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      Text("Description: ${voyage["description"]}"),
                                      const SizedBox(height: 5),
                                      Text("Prix: ${voyage["prix"]} TND"),
                                      const SizedBox(height: 5),
                                      Text("Destination: ${voyage["destination"]}"),
                                      const SizedBox(height: 5),
                                      Text("Date départ: ${voyage["date_depart"]}"),
                                      const SizedBox(height: 5),
                                      Text("Date retour: ${voyage["date_retour"]}"),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    child: const Text('Fermer'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}