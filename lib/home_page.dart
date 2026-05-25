import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_wearables_app/connection/stream.dart';
import 'package:smart_wearables_app/media_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title, required this.stream});
  final String title;
  final MyStream stream;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late StreamSubscription _dataSubscription;
  
  // praticamente creo una lista di stringhe che contiene tutti i messaggi arrivati 
  // dal dispositivo BLE
  List<String> logMessages = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _dataSubscription = widget.stream.controller.stream.listen((data) {
      _handleBLEData(data);
    });
  }

  void _handleBLEData(List<int> data) {
    // il primo byte identifica il tipo di messaggio
    String msgType = String.fromCharCode(data[0]);
    List<int> message = data.sublist(1);

    switch (msgType) {

      case 'C': // comando
        String command = String.fromCharCodes(message);
        setState(() {
          logMessages.add("comando arrivato: $command");
        });

        eseguiComando(command);

        break;

      case 'S': // testo
        String text = String.fromCharCodes(message);
        setState(() {
          logMessages.add(text);
        });
        break;

      case 'A': // accelerometro
        List<double> valori = parseNumbers(message);
        setState(() {
          logMessages.add("Accelerometro: ${valori.join('g,\t')}g");
        });
        break;
      
      case 'G': // gyroscopio
        List<double> valori = parseNumbers(message);
        setState(() {
          logMessages.add("Giroscopio: ${valori.join('dps,\t')}dps");
        });
        break;

      case 'B': // barometro
        double valore = parseNumbers(message)[0];
        setState(() {
          logMessages.add("Barometro: ${valore}Pa");
        });
        break;

      case 'M': // magnetometro
        List<double> valori = parseNumbers(message);
        setState(() {
          logMessages.add("Magnetometro: ${valori.join(', ')}");
        });
        break;

      case 'T': // magnetometro
        double valore = parseNumbers(message)[0]; // prendi solo il primo valore
        setState(() {
          logMessages.add("Temperatura: ${valore}°C");
        });
        break;

      default:
        String raw = String.fromCharCodes(message).trim();
        setState(() {
          logMessages.add("Messaggio sconosciuto '$msgType': $raw");
        });
    }

    // scroll automatico verso il basso
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
  }

  void eseguiComando(String comando) async {
    // Comandi supportati:
    // V[0-100] --> imposta il volume (es. V35 = 35%)
    // STOP --> ferma la canzone
    // START --> fa partire la canzone
    // SKIP --> skippa alla prossima canzone
    // MOVING / STATIONARY --> comandi di stato che non richiedono azione

    comando = comando.trim().toUpperCase();

    if (comando.startsWith('V')) {
      // Comando volume: V35 --> 35%
      final volumeStr = comando.substring(1);
      try {
        final volume = int.parse(volumeStr);
        final normalizedVolume = (volume.clamp(0, 100) / 100).toDouble();
        
        // Imposta il volume di sistema
        await MediaController.setVolume(normalizedVolume);
        
        setState(() {
          logMessages.add("✓ Volume impostato a: $volume%");
        });
        
      } catch (e) {
        setState(() {
          logMessages.add("✗ Errore nel parsing del volume: $comando");
        });
      }
    } else if (comando == 'STOP') {
      setState(() {
        logMessages.add("⏹ Comando: STOP - ferma canzone");
      });
      await MediaController.pause();
      
    } else if (comando == 'START') {
      setState(() {
        logMessages.add("▶ Comando: START - avvia canzone");
      });
      await MediaController.play();
      
    } else if (comando == 'SKIP') {
      setState(() {
        logMessages.add("⏭ Comando: SKIP - prossima canzone");
      });
      await MediaController.nextTrack();
      
    } else if (comando == 'MOVING') {
      setState(() {
        logMessages.add("📍 Stato: MOVING");
      });
      
    } else if (comando == 'STATIONARY') {
      setState(() {
        logMessages.add("📌 Stato: STATIONARY");
      });
      
    } else {
      setState(() {
        logMessages.add("❓ Comando non riconosciuto: $comando");
      });
    }
  }

  List<double> parseNumbers(List<int> dati) {
    String payload = String.fromCharCodes(dati).trim();
    if (payload.isEmpty) {
      return [];
    }

    return payload
        .split(' ')
        .where((token) => token.isNotEmpty)
        .map((token) => double.tryParse(token.replaceAll(',', '.')) ?? 0.0)
        .toList();
  }

  @override
  void dispose() {
    _dataSubscription.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // pulsante per pulire il log
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () { // all'evento di onpressed
              setState(() {
                logMessages.clear(); // la stringa di messaggi viene ripulita
              });
            },
          ),
        ],
      ),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: logMessages.length,
        itemBuilder: (context, index) {
          return Padding( // roba grafica
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "[${index + 1}]",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                SelectableText(
                  logMessages[index],
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 14,
                  ),
                ),
                Divider(height: 1),
              ],
            ),
          );
        },
      ),
    );
  }
}