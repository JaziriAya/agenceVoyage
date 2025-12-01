import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class AjoutVoyagePage extends StatefulWidget {
  final Map<String, dynamic>? voyage;

  const AjoutVoyagePage({super.key, this.voyage});

  @override
  State<AjoutVoyagePage> createState() => _AjoutVoyagePageState();
}

class _AjoutVoyagePageState extends State<AjoutVoyagePage> {
  final titre = TextEditingController();
  final description = TextEditingController();
  final prix = TextEditingController();
  final destination = TextEditingController();
  final dateDepart = TextEditingController();
  final dateRetour = TextEditingController();

  File? image;
  Uint8List? imageBytes;
  bool loading = false;
  bool isModification = false;

  @override
  void initState() {
    super.initState();
    if (widget.voyage != null) {
      isModification = true;
      _remplirChamps();
    }
  }

  void _remplirChamps() {
    final v = widget.voyage!;
    titre.text = v["titre"] ?? '';
    description.text = v["description"] ?? '';
    prix.text = v["prix"]?.toString() ?? '';
    destination.text = v["destination"] ?? '';
    dateDepart.text = v["date_depart"] ?? '';
    dateRetour.text = v["date_retour"] ?? '';
  }

  Future pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          setState(() {
            imageBytes = bytes;
            image = File(picked.path);
          });
        } else {
          setState(() => image = File(picked.path));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la sélection: $e")),
      );
    }
  }

  Future<void> saveVoyage() async {
    // Vérification ID pour modification
    if (isModification && (widget.voyage == null || widget.voyage!["id_voyage"] == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur: ID du voyage manquant pour la modification")),
      );
      return;
    }

    // Vérification champs obligatoires
    if (titre.text.isEmpty || 
        description.text.isEmpty || 
        prix.text.isEmpty || 
        destination.text.isEmpty || 
        dateDepart.text.isEmpty || 
        dateRetour.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      var uri = Uri.parse(
        isModification 
          ? "http://10.219.99.100/agence_voyage/update_voyage.php"
          : "http://10.219.99.100/agence_voyage/add_voyage.php"
      );

      var request = http.MultipartRequest("POST", uri);

      // Ajouter ID si modification
      if (isModification) {
        request.fields["id_voyage"] = widget.voyage!["id_voyage"].toString();
      }

      // Champs texte
      request.fields["titre"] = titre.text;
      request.fields["description"] = description.text;
      request.fields["prix"] = prix.text;
      request.fields["destination"] = destination.text;
      request.fields["date_depart"] = dateDepart.text;
      request.fields["date_retour"] = dateRetour.text;

      // Gestion image
      if ((kIsWeb && imageBytes != null) || (!kIsWeb && image != null)) {
        if (kIsWeb && imageBytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              "image",
              imageBytes!,
              filename: 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
            ),
          );
        } else if (!kIsWeb && image != null) {
          request.files.add(
            await http.MultipartFile.fromPath("image", image!.path),
          );
        }
      }

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final result = json.decode(responseBody);

      setState(() => loading = false);

      if (result["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Opération réussie ✅")),
        );
        Navigator.pop(context); // Retour à la liste
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Erreur serveur")),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de connexion: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isModification ? "Modifier le voyage" : "Ajouter un voyage"),
        backgroundColor: isModification ? Colors.orange : Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titre,
              decoration: const InputDecoration(
                labelText: "Titre du voyage",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: prix,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Prix (TND)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: destination,
              decoration: const InputDecoration(
                labelText: "Destination",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: dateDepart,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Date départ",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                  initialDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    dateDepart.text =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  });
                }
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: dateRetour,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Date retour",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                  initialDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    dateRetour.text =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  if (isModification && (image == null && imageBytes == null))
                    const Text(
                      "Image actuelle conservée",
                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  if ((kIsWeb && imageBytes != null) || (!kIsWeb && image != null)) ...[
                    kIsWeb
                        ? Image.memory(
                            imageBytes!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            image!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                    const SizedBox(height: 10),
                  ],
                  ElevatedButton.icon(
                    onPressed: pickImage,
                    icon: const Icon(Icons.photo_library),
                    label: Text(isModification ? "Changer l'image" : "Choisir une image"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isModification ? Colors.orange : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  if ((kIsWeb && imageBytes == null) || (!kIsWeb && image == null))
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        isModification ? "Image actuelle sera conservée" : "Aucune image sélectionnée",
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: isModification ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            loading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saveVoyage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isModification ? Colors.orange : Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        isModification ? "Modifier le voyage" : "Ajouter le voyage",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
