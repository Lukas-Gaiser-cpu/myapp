import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:convert';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'statistics_screen.dart'; // Import the statistics screen

// 1. DAS MODELL: Hier definieren wir, was eine Zigarre ist.
class Cigar {
  String name;
  String brand;
  String origin;
  int ringGauge;
  double length;
  int stock;
  double price; // Preis pro Stück
  DateTime purchaseDate; // Kaufdatum
  String format;
  String strength;
  double ratingTaste;
  double ratingDraw;
  double ratingBurn;
  String notes;
  String duration; // Neu: Rauchdauer

  Cigar({
    required this.name,
    required this.brand,
    required this.origin,
    required this.ringGauge,
    required this.length,
    required this.stock,
    this.price = 0.0,
    DateTime? purchaseDate,
    this.format = '',
    this.strength = '',
    this.ratingTaste = 0.0,
    this.ratingDraw = 0.0,
    this.ratingBurn = 0.0,
    this.notes = '',
    this.duration = '45min - 60min', // Standardwert
  }) : purchaseDate = purchaseDate ?? DateTime.now(); // Standard: Heute

  // Berechnet die Durchschnittsbewertung
  double get averageRating {
    final ratings = [
      ratingTaste,
      ratingDraw,
      ratingBurn,
    ].where((r) => r > 0).toList();
    if (ratings.isEmpty) return 0.0;
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'ringGauge': ringGauge,
    'length': length,
    'stock': stock,
    'brand': brand,
    'origin': origin,
    'price': price,
    'purchaseDate': purchaseDate.toIso8601String(),
    'format': format,
    'strength': strength,
    'ratingTaste': ratingTaste,
    'ratingDraw': ratingDraw,
    'ratingBurn': ratingBurn,
    'notes': notes,
    'duration': duration,
  };
  // Neu: Erstellt Zigarre aus Text
  factory Cigar.fromJson(Map<String, dynamic> json) => Cigar(
    name: json['name'] ?? 'Unbekannt',
    ringGauge: (json['ringGauge'] as num?)?.toInt() ?? 0,
    length: (json['length'] as num?)?.toDouble() ?? 0.0,
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    brand: json['brand'] ?? "",
    origin: json['origin'] ?? "", // Verhindert Absturz bei leeren Daten
    price: (json['price'] as num?)?.toDouble() ?? 0.0,
    purchaseDate: json['purchaseDate'] != null
        ? DateTime.tryParse(json['purchaseDate']) ?? DateTime.now()
        : DateTime.now(),
    format: json['format'] ?? '',
    strength: json['strength'] ?? '',
    ratingTaste: (json['ratingTaste'] as num?)?.toDouble() ?? 0.0,
    ratingDraw: (json['ratingDraw'] as num?)?.toDouble() ?? 0.0,
    ratingBurn: (json['ratingBurn'] as num?)?.toDouble() ?? 0.0,
    notes: json['notes'] ?? '',
    duration: json['duration'] ?? '45min - 60min',
  );
}

// Klasse für Logbuch-Einträge (Historie)
class LogEntry {
  String name;
  String brand;
  DateTime date;

  LogEntry({required this.name, required this.brand, required this.date});

  Map<String, dynamic> toJson() => {
        'name': name,
        'brand': brand,
        'date': date.toIso8601String(),
      };

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
        name: json['name'],
        brand: json['brand'],
        date: DateTime.parse(json['date']),
      );
}

// --- STATISCHE BASIS-DATEN ---
const List<String> kBasisMarken = [
  "Cohiba", "Montecristo", "Romeo y Julieta", "Partagás", "Hoyo de Monterrey",
  "Davidoff", "Arturo Fuente", "Padrón", "Oliva", "Rocky Patel",
  "Perdomo", "My Father", "Alec Bradley", "Camacho", "Punch",
  "Bolivar", "H. Upmann", "Trinidad", "La Gloria Cubana", "Drew Estate"
];

const List<String> kBasisFormate = [
  "Robusto", "Toro", "Churchill", "Corona", "Panetela", "Gordo", "Torpedo", "Lancero", "Lonsdale"
];

const List<String> kBasisLaender = [
  "Kuba", "Dominikanische Republik", "Nicaragua", "Honduras", "Brasilien", "Mexiko", "USA"
];

// Die gewünschten Zeitfenster für den Slider
const List<String> kRauchDauerOptionen = [
  "< 20 min", "20min - 45 min", "45min - 60min", "60min - 90min", "> 90 min", "> 120 min"
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZigarrenApp());
}

// 2. DIE APP-STRUKTUR: Das Grundgerüst mit dem blauen Balken oben.
class ZigarrenApp extends StatelessWidget {
  const ZigarrenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange), // Passend zum Thema ;)
      home: const CigarListScreen(),
    );
  }
}

// 3. DER BILDSCHIRM: Hier verwalten wir die Liste und den Zustand.
class CigarListScreen extends StatefulWidget {
  const CigarListScreen({super.key});

  @override
  State<CigarListScreen> createState() => _CigarListScreenState();
}

class _CigarListScreenState extends State<CigarListScreen> {
  // Unsere vorläufige Liste (später kommt das aus einer Datenbank)
  List<Cigar> meineZigarren = [];
  List<LogEntry> _logbook = []; // Liste für gerauchte Zigarren
  String _searchQuery = ""; // Suchtext
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData(); // Lädt die Daten beim Start
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    // Wandelt die Liste in einen langen Text um
    await prefs.setString('zigarren_liste', jsonEncode(meineZigarren.map((c) => c.toJson()).toList()));
    // Speichert auch das Logbuch
    await prefs.setString('zigarren_logbuch', jsonEncode(_logbook.map((e) => e.toJson()).toList()));
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonList = prefs.getString('zigarren_liste');
      final String? jsonLog = prefs.getString('zigarren_logbuch');
      
      await Future.delayed(const Duration(milliseconds: 500));

      if (jsonList != null) {
        final List<dynamic> decoded = jsonDecode(jsonList);
        final List<dynamic> decodedLog = jsonLog != null ? jsonDecode(jsonLog) : [];
        setState(() {
          meineZigarren = decoded.map((item) => Cigar.fromJson(item)).toList();
          _logbook = decodedLog.map((item) => LogEntry.fromJson(item)).toList();
        _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("fehler beim laden: $e");
      setState(() => _isLoading = false);
      }
    }

  // Hilfswidget für Auto-Complete Textfelder
  // Kombiniert vorhandene Daten + Basiswissen und filtert Duplikate
  Widget _buildAutocompleteField({
    required TextEditingController controller,
    required String label,
    required List<String> baseOptions,
    required String Function(Cigar) selector,
  }) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: controller.text),
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        final input = textEditingValue.text.toLowerCase();

        // 1. Sammle Werte aus der aktuellen Liste (User-Daten)
        final Set<String> options = meineZigarren
            .map(selector)
            .where((s) => s.trim().isNotEmpty)
            .toSet();

        // 2. Füge Basis-Wissen hinzu
        options.addAll(baseOptions);

        // 3. Filtern nach Eingabe
        final filtered = options.where((option) => option.toLowerCase().contains(input));

        // Wenn Eingabe exakt mit dem einzigen Vorschlag übereinstimmt -> Liste ausblenden
        if (filtered.length == 1 && filtered.first == textEditingValue.text) {
          return const Iterable<String>.empty();
        }
        return filtered;
      },
      onSelected: (String selection) {
        controller.text = selection;
        FocusScope.of(context).unfocus(); // Schließt Tastatur und Vorschläge nach Auswahl
      },
      fieldViewBuilder: (context, fieldTextEditingController, focusNode, onFieldSubmitted) {
        // Wichtig: Wir synchronisieren den internen Controller mit unserem externen 'controller'
        return TextField(
          controller: fieldTextEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(labelText: label),
          onChanged: (text) => controller.text = text, // Speichert Eingabe auch ohne Auswahl
        );
      },
    );
  }

  // Funktion für den Zufalls-Dialog (Würfel)
  void _showRandomSelector() {
    // Standardwert für den Slider (Index 2 = 45-60min)
    double sliderValue = 2.0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.casino, color: Colors.orange),
                  SizedBox(width: 10),
                  Text("Zufalls-Zigarre"),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Wie viel Zeit hast du im Moment?"),
                  const SizedBox(height: 20),
                  Text(
                    kRauchDauerOptionen[sliderValue.toInt()],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.brown),
                  ),
                  Slider(
                    value: sliderValue,
                    min: 0,
                    max: (kRauchDauerOptionen.length - 1).toDouble(),
                    divisions: kRauchDauerOptionen.length - 1,
                    label: kRauchDauerOptionen[sliderValue.toInt()],
                    onChanged: (val) {
                      setStateDialog(() {
                        sliderValue = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Abbrechen"),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Schließt Auswahl-Dialog
                    _pickRandomCigar(kRauchDauerOptionen[sliderValue.toInt()]);
                  },
                  child: const Text("Würfeln!"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Funktion, um das Eingabefenster zu zeigen
  void _showAddCigarDialog({Cigar? cigarToEdit}) {
    final isEditing = cigarToEdit != null;

    // Controller, um die Textfelder zu verwalten (wichtig für's Bearbeiten)
    final nameController = TextEditingController(
      text: isEditing ? cigarToEdit.name : '',
    );
    final brandController = TextEditingController(
      text: isEditing ? cigarToEdit.brand : '',
    );
    final originController = TextEditingController(
      text: isEditing ? cigarToEdit.origin : '',
    );
    final ringController = TextEditingController(
      text: isEditing ? cigarToEdit.ringGauge.toString() : '',
    );
    final lengthController = TextEditingController(
      text: isEditing ? cigarToEdit.length.toString() : '',
    );
    final priceController = TextEditingController(
      text: isEditing ? cigarToEdit.price.toString() : '',
    );
    final formatController = TextEditingController(
      text: isEditing ? cigarToEdit.format : '',
    );
    String strengthValue = 'Mittel';
    
    // Index für den Slider finden
    int durationIndex = 2; // Default 45-60
    if (isEditing && kRauchDauerOptionen.contains(cigarToEdit.duration)) {
      durationIndex = kRauchDauerOptionen.indexOf(cigarToEdit.duration);
    }
    double durationSliderValue = durationIndex.toDouble();

    // Datumsvariable für den Dialog
    DateTime selectedDate = isEditing
        ? cigarToEdit.purchaseDate
        : DateTime.now();

    showDialog(
      context: context,
      builder: (dialogContext) {
        // StatefulBuilder ermöglicht das Aktualisieren des Datums innerhalb des Dialogs
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEditing ? "Zigarre bearbeiten" : "Neue Zigarre"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Name *"),
                    ),
                    _buildAutocompleteField(
                      controller: brandController,
                      label: "Marke *",
                      baseOptions: kBasisMarken,
                      selector: (c) => c.brand,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ringController,
                            decoration: const InputDecoration(
                              labelText: "Ringmaß",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: lengthController,
                            decoration: const InputDecoration(
                              labelText: "Länge (mm)",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    _buildAutocompleteField(
                      controller: formatController,
                      label: "Format (z.B. Robusto)",
                      baseOptions: kBasisFormate,
                      selector: (c) => c.format,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue:
                          ['Mild', 'Mittel', 'Stark'].contains(strengthValue)
                          ? strengthValue
                          : 'Mittel',
                      decoration: const InputDecoration(labelText: "Stärke"),
                      items: ['Mild', 'Mittel', 'Stark'].map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(val),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          setStateDialog(() {
                            strengthValue = newValue;
                          });
                        }
                      },
                    ),
                    _buildAutocompleteField(
                      controller: originController,
                      label: "Land",
                      baseOptions: kBasisLaender,
                      selector: (c) => c.origin,
                    ),
                    const SizedBox(height: 16),
                    const Text("Rauchdauer", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    // Anzeige des aktuellen Werts über dem Slider
                    Text(
                      kRauchDauerOptionen[durationSliderValue.toInt()],
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                    ),
                    Slider(
                      value: durationSliderValue,
                      min: 0,
                      max: (kRauchDauerOptionen.length - 1).toDouble(),
                      divisions: kRauchDauerOptionen.length - 1,
                      label: kRauchDauerOptionen[durationSliderValue.toInt()],
                      onChanged: (val) {
                        setStateDialog(() {
                          durationSliderValue = val;
                        });
                      },
                    ),
                    TextField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: "Preis (€)"),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "Kaufdatum: ${selectedDate.day}.${selectedDate.month}.${selectedDate.year}",
                          ),
                        ),
                        TextButton(
                          child: const Text("Ändern"),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setStateDialog(() {
                                selectedDate = picked;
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
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Abbrechen"),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text;
                    final brand = brandController.text;

                    if (name.trim().isEmpty || brand.trim().isEmpty) {
                      // Zeigt einen Dialog im Vordergrund, statt einer verdeckten SnackBar
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Fehlende Eingabe'),
                          content: const Text(
                            'Bitte füllen Sie mindestens Name und Marke aus.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Okay'),
                            ),
                          ],
                        ),
                      );
                      return; // Bricht das Speichern ab
                    }

                    final ring = int.tryParse(ringController.text) ?? 0;
                    final length =
                        double.tryParse(lengthController.text) ?? 0.0;
                    final origin = originController.text;
                    final price =
                        double.tryParse(
                          priceController.text.replaceAll(',', '.'),
                        ) ??
                        0.0;
                    final format = formatController.text;
                    final strength = strengthValue;
                    final duration = kRauchDauerOptionen[durationSliderValue.toInt()];

                    // Prüfung auf Duplikate bei Neueinträgen
                    if (!isEditing) {
                      final exists = meineZigarren.any(
                        (c) =>
                            c.name.trim().toLowerCase() ==
                                name.trim().toLowerCase() &&
                            c.brand.trim().toLowerCase() ==
                                brand.trim().toLowerCase(),
                      );
                      if (exists) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Doppelter Eintrag'),
                            content: const Text(
                              'Diese Zigarre existiert bereits in deiner Liste.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Okay'),
                              ),
                            ],
                          ),
                        );
                        return; // Bricht das Speichern ab
                      }
                    }

                    setState(() {
                      if (isEditing) {
                        // Bestehende Zigarre aktualisieren
                        cigarToEdit.name = name;
                        cigarToEdit.brand = brand;
                        cigarToEdit.origin = origin;
                        cigarToEdit.ringGauge = ring;
                        cigarToEdit.length = length;
                        cigarToEdit.price = price;
                        cigarToEdit.purchaseDate = selectedDate;
                        cigarToEdit.format = format;
                        cigarToEdit.strength = strength;
                        cigarToEdit.duration = duration;
                      } else {
                        // Neue Zigarre hinzufügen
                        meineZigarren.add(
                          Cigar(
                            name: name,
                            brand: brand,
                            origin: origin,
                            ringGauge: ring,
                            length: length,
                            stock: 1,
                            price: price,
                            purchaseDate: selectedDate,
                            format: format,
                            strength: strength,
                            duration: duration,
                          ),
                        );
                      }
                    });
                    _saveData();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Speichern"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Hilfsfunktion: Berechnet Lagerdauer kurz (z.B. "5M")
  String _calculateShortDuration(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    final days = diff.inDays;
    if (days < 30) return "${days}T"; // Tage
    if (days < 365) return "${(days / 30).floor()}M"; // Monate
    return "${(days / 365).floor()}J"; // Jahre
  }

  void _showDetailDialog(Cigar cigar) {
    showDialog(
      context: context,
      builder: (ctx) {
        // Lokaler State für die Bewertungen und Notizen im Dialog
        double tempTaste = cigar.ratingTaste;
        double tempDraw = cigar.ratingDraw;
        double tempBurn = cigar.ratingBurn;
        final notesController = TextEditingController(text: cigar.notes);

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(cigar.name),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRatingRow(
                      "Geschmack:",
                      tempTaste,
                      (rating) => setStateDialog(() => tempTaste = rating),
                    ),
                    _buildRatingRow(
                      "Rauchbarkeit:",
                      tempDraw,
                      (rating) => setStateDialog(() => tempDraw = rating),
                    ),
                    _buildRatingRow(
                      "Abbrand:",
                      tempBurn,
                      (rating) => setStateDialog(() => tempBurn = rating),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: "Notizen",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const Divider(height: 20),
                    Text("Format: ${cigar.format}"),
                    Text("Stärke: ${cigar.strength}"),
                    Text("Rauchdauer: ${cigar.duration}"),
                    Text("Preis: ${cigar.price.toStringAsFixed(2)} €"),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Abbrechen"),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      cigar.ratingTaste = tempTaste;
                      cigar.ratingDraw = tempDraw;
                      cigar.ratingBurn = tempBurn;
                      cigar.notes = notesController.text;
                    });
                    _saveData();
                    Navigator.pop(ctx);
                  },
                  child: const Text("Speichern"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Hilfs-Widget für die Rating-Zeilen im Dialog
  Widget _buildRatingRow(
    String label,
    double currentRating,
    Function(double) onRatingUpdate,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        RatingBar.builder(
          initialRating: currentRating,
          minRating: 1,
          direction: Axis.horizontal,
          itemCount: 5,
          itemSize: 25.0,
          itemBuilder: (context, _) =>
              const Icon(Icons.star, color: Colors.amber),
          onRatingUpdate: onRatingUpdate,
        ),
      ],
    );
  }

  // Funktion zum "Rauchen" einer Zigarre
  void _smokeCigar(Cigar cigar) {
    if (cigar.stock > 0) {
      setState(() {
        cigar.stock--;
        _logbook.add(LogEntry(
          name: cigar.name,
          brand: cigar.brand,
          date: DateTime.now(),
        ));
      });
      _saveData();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${cigar.name} ins Logbuch eingetragen.")));
    }
  }

  // Logik um Zigarre auszuwählen und anzuzeigen
  void _pickRandomCigar(String selectedDuration) {
    // Filter: Nur Zigarren mit Bestand > 0 und passender Dauer
    final candidates = meineZigarren.where((c) => 
      c.stock > 0 && c.duration == selectedDuration
    ).toList();

    if (candidates.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Nichts gefunden"),
          content: Text("Du hast leider keine Zigarre mit der Dauer '$selectedDuration' im Bestand."),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
        ),
      );
      return;
    }

    // Zufällige Auswahl
    final random = Random();
    final winner = candidates[random.nextInt(candidates.length)];

    // Ergebnis zeigen (wir nutzen einfach den existierenden Detail-Dialog)
    // Optional: Konfetti oder Animation hier einfügen ;)
    _showDetailDialog(winner);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Der Würfel ist gefallen: ${winner.name}!")),
    );
  }

  void _showDeleteConfirmationDialog(Cigar cigar) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text(
          'Möchten Sie "${cigar.name}" wirklich endgültig löschen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              setState(() => meineZigarren.remove(cigar));
              _saveData();
              Navigator.pop(ctx);
            },
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Berechnung der Werte (Sicherheits-Check inklusive)
    int totalCount = 0;
    double totalValue = 0.0;

    if (meineZigarren.isNotEmpty) {
      totalCount = meineZigarren.fold(0, (sum, item) => sum + item.stock);
      totalValue = meineZigarren.fold(
        0,
        (sum, item) => sum + (item.stock * item.price),
      );
    }

    // 2. Filterung für die Suche
    final filteredZigarren = meineZigarren.where((cigar) {
      return cigar.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    // 3. Sortierung: Zigarren mit Bestand > 0 nach oben, leere nach unten
    filteredZigarren.sort((a, b) {
      if (a.stock > 0 && b.stock == 0) return -1; // a kommt vor b
      if (a.stock == 0 && b.stock > 0) return 1;  // b kommt vor a
      // Wenn beide Bestand haben (oder beide nicht), sortiere nach Name
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Zigarren ($totalCount) | ${totalValue.toStringAsFixed(2)} €',
          style: const TextStyle(fontSize: 18),
        ),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Text('🎲', style: TextStyle(fontSize: 24)),
            onPressed: _showRandomSelector,
            tooltip: "Zufalls-Zigarre",
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Zigarren App', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Menü', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Humidor'),
              onTap: () {
                Navigator.pop(context); // Schließt Drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Logbuch (Historie)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LogbookScreen(logbook: _logbook)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.show_chart),
              title: const Text('Statistiken'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => StatisticsScreen()),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCigarDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
      body: _isLoading 
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.orange),
                  SizedBox(height: 20),
                  Text("Humidor wird vorbereitet..."),
                ],
              ),
            )
      :Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Suchen',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: filteredZigarren.isEmpty
                ? const Center(
                    child: Text(
                      "Keine Zigarren gefunden.\nKlicke auf + um welche hinzuzufügen!",
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: filteredZigarren.length,
                    itemBuilder: (context, index) {
                      final cigar = filteredZigarren[index];
                      return Dismissible(
                        key: ObjectKey(cigar),
                        background: Container(
                          color: Colors.blue,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            _showAddCigarDialog(cigarToEdit: cigar);
                            return false;
                          }
                          return await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Löschen bestätigen'),
                              content: Text(
                                'Möchten Sie "${cigar.name}" wirklich löschen?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Abbrechen'),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text('Löschen'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) {
                          if (direction == DismissDirection.endToStart) {
                            setState(() => meineZigarren.remove(cigar));
                            _saveData();
                          }
                        },
                        child: InkWell(
                          onTap: () => _showDetailDialog(cigar),
                          child: Card(
                            color: cigar.stock > 0
                                ? Colors.green.shade100
                                : null,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          cigar.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (cigar.averageRating > 0)
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 18,
                                            ),
                                            Text(
                                              cigar.averageRating
                                                  .toStringAsFixed(1),
                                            ),
                                            const SizedBox(width: 8),
                                          ],
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.brown.shade300,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          _calculateShortDuration(
                                            cigar.purchaseDate,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text("${cigar.brand} (${cigar.origin})"),
                                  Row(
                                    children: [
                                      const Icon(Icons.timer, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(
                                        cigar.duration,
                                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                      ),
                                    ],
                                  ),                                  Text(
                                    "Format: ${cigar.format} | Stärke: ${cigar.strength}",
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Text(
                                        "Bestand: ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            if (cigar.stock > 0) cigar.stock--;
                                          });
                                          _saveData();
                                        },
                                      ),
                                      Text(
                                        "${cigar.stock}",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle,
                                          color: Colors.green,
                                        ),
                                        onPressed: () {
                                          setState(() => cigar.stock++);
                                          _saveData();
                                        },
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.smoking_rooms, color: Colors.brown),
                                        tooltip: "Rauchen (ins Logbuch)",
                                        onPressed: cigar.stock > 0 
                                          ? () => _smokeCigar(cigar)
                                          : null, // Deaktiviert wenn kein Bestand
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (val) {
                                          if (val == 'edit') {
                                            _showAddCigarDialog(
                                              cigarToEdit: cigar,
                                            );
                                          }
                                          if (val == 'delete') {
                                            _showDeleteConfirmationDialog(
                                              cigar,
                                            );
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Bearbeiten'),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Löschen'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
} // Ende der Klasse

// Neuer Screen für das Logbuch
class LogbookScreen extends StatelessWidget {
  final List<LogEntry> logbook;
  const LogbookScreen({super.key, required this.logbook});

  @override
  Widget build(BuildContext context) {
    // Umgekehrte Reihenfolge für Anzeige (Neueste zuerst)
    final displayList = logbook.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Raucher-Logbuch")),
      body: displayList.isEmpty
          ? const Center(child: Text("Noch keine Einträge im Logbuch."))
          : ListView.builder(
              itemCount: displayList.length,
              itemBuilder: (context, index) {
                final entry = displayList[index];
                return ListTile(
                  leading: const Icon(Icons.history, color: Colors.grey),
                  title: Text(entry.name),
                  subtitle: Text(entry.brand),
                  trailing: Text("${entry.date.day}.${entry.date.month}.${entry.date.year}"),
                );
              },
            ),
    );
  }
}
