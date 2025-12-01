import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReservationPage extends StatefulWidget {
  final Map voyage;
  const ReservationPage({super.key, required this.voyage});

  @override
  _ReservationPageState createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  int nbPersonnes = 1;
  int idUser = 1; // TODO : récupère l'id_user après login

  Future<void> reserver() async {
    final url = Uri.parse("http://localhost/agence_voyage/add_reservation.php");

    final response = await http.post(url, body: {
      "id_user": idUser.toString(),
      "id_voyage": widget.voyage["id_voyage"].toString(),
      "nb_personnes": nbPersonnes.toString(),
    });

    if (response.body == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Réservation effectuée avec succès !")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la réservation")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.voyage;

    return Scaffold(
      appBar: AppBar(title: Text("Réserver : ${v["titre"]}")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.network(v["image"], height: 200, fit: BoxFit.cover),

            const SizedBox(height: 10),

            Text(
              v["titre"],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            Text("${v["prix"]} TND"),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Nombre de personnes :", style: TextStyle(fontSize: 18)),
                DropdownButton<int>(
                  value: nbPersonnes,
                  items: List.generate(
                    10,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text("${i + 1}"),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => nbPersonnes = value!);
                  },
                ),
              ],
            ),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: reserver,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                backgroundColor: Colors.blue,
              ),
              child: const Text(
                "Confirmer la réservation",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}
