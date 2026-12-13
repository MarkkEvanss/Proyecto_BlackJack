import 'dart:io';

List<Jugador> jugadoresSimulados = [];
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
    this.cartas.clear();
    this.puntuacion = 0;
  }

  void anadirCarta(List<List<String>> baraja) {
    if (baraja.isNotEmpty) {
      List<String> cartaActual = baraja.removeAt(0);
      cartas.add(cartaActual);
    }
  }

  int calcularPuntuacion() {
    puntuacion = 0;
    for (int j = 0; j < cartas.length; j++) {
      String numActual = cartas[j][0];

      if (numActual == 'Q' || numActual == 'J' || numActual == 'K') {
        puntuacion += 10;
      } else if (numActual == 'A' || numActual == '1') {
        if (this.nombre.toUpperCase() == 'BOTLISTO') {
          if (this.puntuacion + 10 <= 21) {
            this.puntuacion += 10;
          } else {
            this.puntuacion += 1;
          }
        } else if (this.nombre.toUpperCase() == 'BOTAGRESIVO') {
          this.puntuacion += 10;
        } else {
          if (this.puntuacion + 10 <= 21) {
            this.puntuacion += 10;
          } else {
            this.puntuacion += 1;
          }
        }
      } else {
        this.puntuacion += int.parse(numActual);
      }
    }
    return this.puntuacion;
  }
}

void finalStats() {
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
  for (int i = 0; i < jugadoresSimulados.length; i++) {
    Jugador jugador = jugadoresSimulados[i];
    print(
      formatearFila(jugador.nombre, jugador.partidasJugadas, jugador.victorias),
    );
  }
  print(formatearFila(banca.nombre, banca.partidasJugadas, banca.victorias));
}

void simuladorPartidas() {
  int numpartidas = 0;
  print("========================================");
  print("        SIMULADOR DE PARTIDAS           ");
  print("========================================");
  print("");
  crearJugadores();
  while (true) {
    print("Por favor, escriba cuantas partidas desea simular:");
    try {
      numpartidas = int.parse(stdin.readLineSync() ?? '');
      if (numpartidas <= 0) {
        print("Por favor, escriba un número mayor que 0");
        continue;
      } else {
        break;
      }
    } on FormatException {
      print("Por favor, escriba un número válido");
    }
  }
  for (int i = 0; i < numpartidas; i++) {
    print("\n--- PARTIDA SIMULADA ${i + 1} ---");
    JugarPartidaSimulada();
  }
  finalStats();
}

void crearJugadores() {
  jugadoresSimulados.clear();
  for (int i = 0; i < 3; i++) {
    String tipoBot = "";
    print(
      "Que tipo de bot desea que sea el bot ${i + 1} (Listo (L) o Agresivo (A)): ",
    );
    while (true) {
      tipoBot = (stdin.readLineSync() ?? '').trim().toUpperCase();
      if (tipoBot == "LISTO" || tipoBot == "L") {
        tipoBot = "BotListo";
        break;
      } else if (tipoBot == "AGRESIVO" || tipoBot == "A") {
        tipoBot = "BotAgresivo";
        break;
      } else {
        print("Por favor, escriba Listo o Agresivo");
      }
    }

    Jugador player = Jugador(tipoBot, [], 0, 0, 0);
    jugadoresSimulados.add(player);
  }
}

void ordenJugadores(List<Jugador> ordenMesa) {
  ordenMesa.shuffle();
  ordenMesa.add(banca);
}

void JugarPartidaSimulada() {
  baraja.clear();
  banca.reiniciarMano(); // Vaciamos la mano de la Banca antes de empezar
  for (int i = 0; i < jugadoresSimulados.length; i++) {
    jugadoresSimulados[i].reiniciarMano();
  }

  crearbaraja(baraja);
  barajar(baraja);
  List<Jugador> ordenMesa = [...jugadoresSimulados];
  ordenJugadores(ordenMesa);

  // Reparto de 2 cartas a TODOS los de la mesa (incluyendo la Banca)
  for (int i = 0; i < 2; i++) {
    for (int j = 0; j < ordenMesa.length; j++) {
      ordenMesa[j].anadirCarta(baraja);
    }
  }

  turnos(baraja, ordenMesa);
  decidirGanador(ordenMesa);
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

void barajar(List<List<String>> barajaDestino) {
  barajaDestino.shuffle();
}

void turnos(List<List<String>> baraja, List<Jugador> ordenMesa) {
  for (int i = 0; i < ordenMesa.length; i++) {
    Jugador jugadorActual = ordenMesa[i];

    if (jugadorActual.nombre == 'BotListo') {
      while (jugadorActual.calcularPuntuacion() < 15) {
        jugadorActual.anadirCarta(baraja);
      }
    } else if (jugadorActual.nombre == 'BotAgresivo') {
      while (jugadorActual.calcularPuntuacion() < 18) {
        jugadorActual.anadirCarta(baraja);
      }
    } else if (jugadorActual.nombre == "Banca") {
      while (jugadorActual.calcularPuntuacion() <= 16) {
        jugadorActual.anadirCarta(baraja);
      }
    }
  }
}

void decidirGanador(List<Jugador> ordenMesa) {
  print("\n==========================================");
  print("                RESULTADO                 ");
  print("==========================================");

  banca.partidasJugadas += 3;
  int puntosBanca = banca.calcularPuntuacion();
  bool bancaSePaso = puntosBanca > 21;

  if (bancaSePaso) {
    print("¡La Banca se ha pasado de 21 ($puntosBanca puntos)!");
    puntosBanca = 0;
  }

  int puntosGanadosBanca = 0;

  for (int i = 0; i < 3; i++) {
    Jugador jugador = ordenMesa[i];
    jugador.partidasJugadas += 1;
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
    } else if (!bancaSePaso && puntosBanca > puntosJugador) {
      // Si la Banca no se pasó de 21 y tiene mayor puntuación que el jugador, suma +1 victoria
      print(
        "${jugador.nombre}: \t$puntosJugador puntos \t-> PIERDE (Banca +1 pt)",
      );
      banca.victorias += 1;
      puntosGanadosBanca++;
    } else {
      print(
        "${jugador.nombre}: \t$puntosJugador puntos \t-> EMPATE / SIN PUNTOS",
      );
    }
  }

  print(
    "BANCA: \t\t$puntosBanca puntos \t-> Suma +$puntosGanadosBanca victoria(s) en esta ronda",
  );
  print("==========================================\n");
}
