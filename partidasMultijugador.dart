import 'dart:io';

List<Jugador> jugadoresTotales = [];
List<List<String>> baraja = [];

Jugador banca = Jugador('Banca', [], 0, 0, 0);

class Jugador {
  String nombre;
  List<List<String>> cartas;
  int puntuacion;
  int victorias;
  int partidasJugadas;

  Jugador(
    this.nombre,
    this.cartas,
    this.puntuacion,
    this.victorias,
    this.partidasJugadas,
  );

  void reiniciarMano() {
    cartas.clear();
    puntuacion = 0;
  }

  void anadirCarta(List<List<String>> baraja) {
    if (baraja.isNotEmpty) {
      List<String> cartaActual = baraja.removeAt(0);
      cartas.add(cartaActual);
    }
  }

  List<String> dibujarCarta(List<String> carta) {
    String numero = carta[0];
    String palo = carta[1];

    String numIzq = numero.padRight(2);
    String numDer = numero.padLeft(2);

    return [
      "┌─────┐",
      "| $numIzq  |",
      "|  $palo   |",
      "|  $numDer |",
      "└─────┘",
    ];
  }

  void mostrarMano(List<List<String>> mano) {
    List<List<String>> cartasDibujadas = mano
        .map((c) => dibujarCarta(c))
        .toList();
    for (int fila = 0; fila < 5; fila++) {
      String lineaHorizontal = "";
      for (var carta in cartasDibujadas) {
        lineaHorizontal += "${carta[fila]} ";
      }
      print(lineaHorizontal);
    }
  }

  int calcularPuntuacion() {
    puntuacion = 0;
    for (int j = 0; j < cartas.length; j++) {
      String numActual = cartas[j][0];

      if (numActual == 'Q' || numActual == 'J' || numActual == 'K') {
        puntuacion += 10;
      } else if (numActual == 'A' || numActual == '1') {
        String nombreMayus = nombre.toUpperCase();
        if (nombreMayus == 'BOTLISTO' || nombreMayus == 'BANCA') {
          if (puntuacion + 10 <= 21) {
            puntuacion += 10;
          } else {
            puntuacion += 1;
          }
        } else if (nombreMayus == 'BOTAGRESIVO') {
          puntuacion += 10;
        } else {
          // Jugador humano elige 1 o 10
          while (true) {
            stdout.write(
              "$nombre, tienes un As (${cartas[j][0]}${cartas[j][1]}). ¿Quieres que valga 1 o 10?: ",
            );
            int? valorAs = int.tryParse(stdin.readLineSync() ?? '');
            if (valorAs == 1 || valorAs == 10) {
              puntuacion += valorAs!;
              break;
            }
            print("Por favor, escribe 1 o 10.");
          }
        }
      } else {
        puntuacion += int.parse(numActual);
      }
    }
    return puntuacion;
  }
}

void mostrarStats() {
  String formatearFila(String nombre, int jugadas, int ganadas) {
    double porcentaje = (jugadas > 0) ? (ganadas / jugadas) * 100 : 0.0;
    String textoPorcentaje = "${porcentaje.toStringAsFixed(1)}%";
    return nombre.padRight(16) +
        jugadas.toString().padLeft(10) +
        ganadas.toString().padLeft(10) +
        textoPorcentaje.padLeft(16);
  }

  print("====================================================");
  print("               ESTADÍSTICAS DEL JUEGO               ");
  print("====================================================");
  print(
    "PARTICIPANTE".padRight(16) +
        "JUGADAS".padLeft(10) +
        "GANADAS".padLeft(10) +
        "%VICTORIAS".padLeft(16),
  );
  print("----------------------------------------------------");
  for (int i = 0; i < jugadoresTotales.length; i++) {
    Jugador jugador = jugadoresTotales[i];
    if (jugador.nombre == 'Banca') continue; // Evita duplicar la Banca
    print(
      formatearFila(jugador.nombre, jugador.partidasJugadas, jugador.victorias),
    );
  }
  print(formatearFila(banca.nombre, banca.partidasJugadas, banca.victorias));
  print("====================================================\n");
}

void crearJugadores() {
  jugadoresTotales.clear();
  int tamanoJugadores = 0;

  while (true) {
    print("Ingrese el número de jugadores sin contar a la Banca (3-11): ");
    String? input = stdin.readLineSync();
    if (input != null) {
      tamanoJugadores = int.tryParse(input) ?? 0;
      if (tamanoJugadores >= 3 && tamanoJugadores <= 11) {
        break;
      }
    }
    print("Número inválido. Por favor, ingrese un número entre 4 y 12.");
  }

  for (int i = 0; i < tamanoJugadores; i++) {
    print(
      "Participante ${i + 1}: escribe Listo (L), Agresivo (A) o tu nombre si eres humano: ",
    );
    String entradaOriginal = (stdin.readLineSync() ?? '').trim();
    String entradaMayus = entradaOriginal.toUpperCase();

    String nombreJugador;
    if (entradaMayus == "LISTO" || entradaMayus == "L") {
      nombreJugador = "BotListo";
    } else if (entradaMayus == "AGRESIVO" || entradaMayus == "A") {
      nombreJugador = "BotAgresivo";
    } else {
      nombreJugador = entradaOriginal.isEmpty
          ? "Jugador ${i + 1}"
          : entradaOriginal;
    }

    jugadoresTotales.add(Jugador(nombreJugador, [], 0, 0, 0));
  }
}

void ordenJugadores(List<Jugador> ordenMesa) {
  ordenMesa.shuffle();
  ordenMesa.add(banca);
}

void partidasMultijugador() {
  print("========================================");
  print("         PARTIDAS MULTIJUGADOR          ");
  print("========================================");
  baraja.clear();
  banca.reiniciarMano();
  crearJugadores();
  numBarajas();
  baraja.shuffle();
  ordenJugadores(jugadoresTotales);
  repartirCartas(baraja, jugadoresTotales);
  turnos(baraja, jugadoresTotales);
  decidirGanador(jugadoresTotales);
  mostrarStats();
  baraja.clear();
  jugadoresTotales.clear();
  return;
}

void repartirCartas(List<List<String>> baraja, List<Jugador> jugadoresTotales) {
  for (int i = 0; i < 2; i++) {
    for (int j = 0; j < jugadoresTotales.length; j++) {
      Jugador jugadorActual = jugadoresTotales[j];
      print("\nRepartiendo carta a: ${jugadorActual.nombre}");
      jugadorActual.anadirCarta(baraja);
      jugadorActual.mostrarMano([jugadorActual.cartas.last]);
    }

    while (true) {
      print("\nPor favor, pulse Enter para seguir...");
      String enter = stdin.readLineSync() ?? '';
      if (enter == "") {
        break;
      } else {
        print("Por favor, pulse solo ENTER");
      }
    }
  }
}

void turnos(List<List<String>> baraja, List<Jugador> jugadoresTotales) {
  for (int i = 0; i < jugadoresTotales.length; i++) {
    Jugador jugadorActual = jugadoresTotales[i];

    if (jugadorActual.nombre == 'BotListo') {
      print("\n--- TURNO: BOT LISTO ---");
      while (jugadorActual.calcularPuntuacion() < 15) {
        jugadorActual.anadirCarta(baraja);
      }
      jugadorActual.mostrarMano(jugadorActual.cartas);
    } else if (jugadorActual.nombre == 'BotAgresivo') {
      print("\n--- TURNO: BOT AGRESIVO ---");
      while (jugadorActual.calcularPuntuacion() < 18) {
        jugadorActual.anadirCarta(baraja);
      }
      jugadorActual.mostrarMano(jugadorActual.cartas);
    } else if (jugadorActual.nombre == "Banca") {
      print("\n--- TURNO: BANCA ---");
      while (jugadorActual.calcularPuntuacion() <= 16) {
        jugadorActual.anadirCarta(baraja);
      }
      jugadorActual.mostrarMano(jugadorActual.cartas);
    } else {
      print("\n--- TU TURNO (${jugadorActual.nombre}) ---");
      jugadorActual.mostrarMano(jugadorActual.cartas);
      int puntuacionJugador = jugadorActual.calcularPuntuacion();
      print("Tu puntuación actual: $puntuacionJugador");

      while (true) {
        print("¿Desea JUGAR otra carta o PLANTARSE?:");
        String opcion = (stdin.readLineSync() ?? '').trim().toUpperCase();
        if (opcion == "JUGAR") {
          jugadorActual.anadirCarta(baraja);
          print("Has decidido jugar otra carta:");
          jugadorActual.mostrarMano(jugadorActual.cartas);
          puntuacionJugador = jugadorActual.calcularPuntuacion();
          print("Puntuación actual: $puntuacionJugador");
          if (puntuacionJugador > 21) {
            print("¡Te has pasado de 21!");
            break;
          }
        } else if (opcion == "PLANTARSE") {
          print("Te plantas con una puntuación de $puntuacionJugador");
          break;
        } else {
          print("Por favor, escriba JUGAR o PLANTARSE.");
        }
      }
    }
  }
}

void numBarajas() {
  int cantidad = 1;
  if (jugadoresTotales.length <= 4) {
    cantidad = 1;
  } else if (jugadoresTotales.length <= 8) {
    cantidad = 2;
  } else if (jugadoresTotales.length <= 12) {
    cantidad = 3;
  }
  for (int i = 0; i < cantidad; i++) {
    crearbaraja(baraja);
  }
}

void crearbaraja(List<List<String>> barajaDestino) {
  List<String> simbolos = ['♥', '♦', '♣', '♠'];
  List<String> numeros = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    'J',
    'Q',
    'K',
  ];
  for (int i = 0; i < simbolos.length; i++) {
    for (int j = 0; j < numeros.length; j++) {
      barajaDestino.add([numeros[j], simbolos[i]]);
    }
  }
}

void decidirGanador(List<Jugador> ordenMesa) {
  print("\n==========================================");
  print("                RESULTADO                 ");
  print("==========================================");

  int puntosBanca = banca.calcularPuntuacion();
  if (puntosBanca > 21) {
    print("¡La Banca se ha pasado de 21 ($puntosBanca puntos)!");
    puntosBanca = 0;
  }

  int jugadoresVencidosPorBanca = 0;
  int totalJugadores = 0;

  for (int i = 0; i < ordenMesa.length; i++) {
    Jugador jugador = ordenMesa[i];
    if (jugador.nombre == 'Banca') continue;

    totalJugadores++;
    jugador.partidasJugadas += 1;
    banca.partidasJugadas += 1;
    int puntosJugador = jugador.calcularPuntuacion();

    if (puntosJugador > 21) {
      print(
        "${jugador.nombre} pierde por sobrepasar 21 ($puntosJugador puntos)",
      );
      puntosJugador = 0;
    }

    if (puntosJugador > puntosBanca) {
      print("${jugador.nombre}: \t$puntosJugador puntos \t-> GANA (+1 pt)");
      jugador.victorias += 1;
    } else {
      print("${jugador.nombre}: \t$puntosJugador puntos \t-> PIERDE");
      jugadoresVencidosPorBanca++;
      banca.victorias++;
    }
  }

  if (jugadoresVencidosPorBanca == totalJugadores) {
    banca.victorias += totalJugadores;
    print(
      "BANCA: \t\t$puntosBanca puntos \t-> ¡GANA A TODOS! (+$totalJugadores pts)",
    );
  } else {
    print(
      "BANCA: \t\t$puntosBanca puntos \t-> PIERDE (No logró vencer a todos)",
    );
  }
  print("==========================================\n");
}
