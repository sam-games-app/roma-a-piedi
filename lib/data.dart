// Dati dei tre percorsi. Alloggio: Via Orazio, Prati. Metro A più vicina: Lepanto.

class Stop {
  final String name;
  final String time;
  final String note;
  final String leg; // distanza verso la tappa successiva
  final double lat;
  final double lng;
  final String kind; // "stop", "start" oppure "metro"
  const Stop(this.name, this.time, this.note, this.leg, this.lat, this.lng,
      {this.kind = "stop"});
}

class Day {
  final String id;
  final String tab;
  final String sub;
  final String title;
  final String intro;
  final String km;
  final String duration;
  final String notice;
  final List<Stop> stops;
  final List<String> extra;
  const Day(this.id, this.tab, this.sub, this.title, this.intro, this.km,
      this.duration, this.notice, this.stops, this.extra);
}

const days = <Day>[
  Day(
    "g1",
    "Gio 31 dic",
    "Centro storico",
    "Giovedì 31 dicembre, dal pomeriggio",
    "Dal castello alla Scalinata di Spagna in un'ora e mezza di cammino, con la luce che cala. Rientro in metro.",
    "3,7",
    "~1 h 30",
    "Il Pantheon ha orari del 31 «in via di definizione»: la piazza si vede sempre, l'interno va controllato.",
    [
      Stop("Via Orazio", "15:15", "Partenza a piedi: il castello è a 500 metri.",
          "0,5 km · 7 min", 41.9068, 12.4666,
          kind: "start"),
      Stop(
          "Castel Sant'Angelo",
          "15:30",
          "Il ponte con gli angeli del Bernini e il castello visti da fuori. La visita è sabato.",
          "0,9 km · 12 min",
          41.9031,
          12.4663),
      Stop("Piazza Navona", "16:00",
          "Fontana dei Quattro Fiumi e Sant'Agnese in Agone.", "0,4 km · 5 min",
          41.8992, 12.4731),
      Stop(
          "Pantheon",
          "16:30",
          "Interno con biglietto (circa 7 €), piazza e facciata sempre visibili.",
          "0,7 km · 10 min",
          41.8986,
          12.4769),
      Stop(
          "Fontana di Trevi",
          "17:00",
          "Molta folla a fine pomeriggio, ma illuminata è al suo meglio.",
          "0,7 km · 10 min",
          41.9009,
          12.4833),
      Stop(
          "Piazza di Spagna",
          "17:45",
          "Scalinata e Trinità dei Monti. Variante lunga: altri 1 km fino a Piazza del Popolo e al Pincio prima del tramonto.",
          "",
          41.9057,
          12.4823),
      Stop(
          "Metro Spagna → Lepanto",
          "18:15",
          "Linea A, 2 fermate, poi 500 metri a piedi fino a Via Orazio.",
          "",
          41.9116,
          12.4662,
          kind: "metro"),
    ],
    [
      "Dopo cena: il Ponte Sant'Angelo illuminato è a 700 metri dall'alloggio, la passeggiata più comoda.",
      "Concerto di Capodanno al Circo Massimo dalle 21:00 (annunciato dal Comune, ingresso da verificare).",
    ],
  ),
  Day(
    "g2",
    "Ven 1 gen",
    "Roma antica",
    "Venerdì 1 gennaio, Roma antica e Trastevere",
    "Il Colosseo e il Foro sono chiusi: si cammina tra esterni, panorami e Trastevere. Andata in metro, ritorno a piedi.",
    "3,2 + 3,3",
    "~2 h",
    "Colosseo, Foro Romano e Palatino, Musei Vaticani, Castel Sant'Angelo e Galleria Borghese sono chiusi il 1° gennaio. Aperte le Terme di Caracalla (orario regolare).",
    [
      Stop(
          "Metro Lepanto → Colosseo",
          "9:30",
          "Metro A fino a Termini, metro B fino a Colosseo. Circa 30 minuti.",
          "",
          41.9116,
          12.4662,
          kind: "metro"),
      Stop("Colosseo", "10:00", "Solo dall'esterno, con l'Arco di Costantino.",
          "0,9 km · 12 min", 41.8902, 12.4922),
      Stop(
          "Via dei Fori Imperiali",
          "10:45",
          "Belvedere sul Foro di Traiano e sul Foro Romano dall'alto.",
          "0,3 km · 5 min",
          41.8935,
          12.4853),
      Stop(
          "Piazza del Campidoglio",
          "11:15",
          "La piazza di Michelangelo con Marco Aurelio; dal lato destro il panorama sul Foro.",
          "0,2 km · 3 min",
          41.8934,
          12.4828),
      Stop(
          "Altare della Patria",
          "11:45",
          "Gratis fino alla Tomba del Milite Ignoto; la terrazza è a pagamento.",
          "0,7 km · 10 min",
          41.8949,
          12.483),
      Stop(
          "Bocca della Verità",
          "12:15",
          "Portico gratuito, spesso con 15-30 minuti di fila per la foto.",
          "0,5 km · 7 min",
          41.8882,
          12.4814),
      Stop(
          "Isola Tiberina",
          "13:00",
          "Si attraversa Ponte Fabricio, il più antico di Roma ancora in uso.",
          "0,8 km · 12 min",
          41.8905,
          12.4777),
      Stop(
          "Santa Maria in Trastevere",
          "13:30",
          "Pranzo nelle vie del rione, poi la basilica con i mosaici dorati.",
          "3,3 km a piedi fino a Via Orazio",
          41.8895,
          12.4698),
      Stop(
          "Ritorno a Via Orazio",
          "15:30",
          "A piedi per Ponte Sisto, Campo de' Fiori e Navona (circa 3,3 km), oppure tram 8 e un taxi.",
          "",
          41.9068,
          12.4666,
          kind: "start"),
    ],
    [
      "Roma Capodarte 2027 (eventi del 1° gennaio, quasi tutti gratuiti nelle edizioni passate): il programma è su culture.roma.it.",
    ],
  ),
  Day(
    "g3",
    "Sab 2 gen",
    "Castello e San Pietro",
    "Sabato 2 gennaio, Castel Sant'Angelo e San Pietro",
    "L'ultima giornata resta vicino all'alloggio: castello al mattino, pranzo a Borgo Pio, San Pietro e tramonto al Gianicolo.",
    "circa 6",
    "~2 h di cammino",
    "Il biglietto di Castel Sant'Angelo costa 18 €, l'undicenne entra gratis. La cupola di San Pietro è a pagamento; zaini oltre 40×35×15 cm non entrano.",
    [
      Stop("Via Orazio", "8:40", "Il castello apre alle 9:00.", "0,5 km · 7 min",
          41.9068, 12.4666,
          kind: "start"),
      Stop(
          "Castel Sant'Angelo",
          "9:00",
          "Sette livelli, dalla rampa elicoidale alla Terrazza dell'Angelo. Meglio con biglietto online.",
          "0,5 km · 7 min",
          41.9031,
          12.4663),
      Stop(
          "Borgo Pio",
          "12:30",
          "Pranzo: Pancia Felice, Borgo & friends, Osteria Nuvolari, tutte a pochi minuti dalla piazza.",
          "0,9 km · 12 min",
          41.9038,
          12.4603),
      Stop(
          "Basilica di San Pietro",
          "14:00",
          "Ingresso gratuito, con la coda ai controlli. Piazza e Via della Conciliazione prima o dopo.",
          "1,7 km · 25 min, in salita",
          41.9022,
          12.4539),
      Stop(
          "Gianicolo",
          "16:15",
          "Panorama su tutta Roma al tramonto, intorno alle 16:50.",
          "2,5 km a piedi fino a Via Orazio, oppure taxi",
          41.8915,
          12.4614),
      Stop(
          "Ritorno a Via Orazio",
          "17:30",
          "Taxi di circa 10 minuti, o a piedi per il Lungotevere.",
          "",
          41.9068,
          12.4666,
          kind: "start"),
    ],
    [
      "Se qualcosa è chiuso: Piazza del Popolo e Pincio (metro A fino a Flaminio), Musei Capitolini, Museo Nazionale Romano, Galleria Borghese con prenotazione obbligatoria.",
      "I biglietti dei Musei Vaticani del 2 gennaio sono esauriti: si può riprovare nei giorni prima.",
    ],
  ),
];

const verifyItems = <String>[
  "Orari del Pantheon il 31 dicembre e il 1° gennaio",
  "Programma Roma Capodarte 2027 su culture.roma.it (musei aperti il 1° gennaio)",
  "Ristorante prenotato per il 31: se è lontano dal centro, accorcia il percorso del giovedì",
  "Biglietto di Castel Sant'Angelo per sabato 2 gennaio, con l'undicenne gratuito",
  "Concerto del Circo Massimo: ingresso gratuito nelle edizioni passate, capienza limitata",
];
