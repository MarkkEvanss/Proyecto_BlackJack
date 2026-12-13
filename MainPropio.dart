import 'dart:io';

import 'simularPartidas.dart';
import 'partidasMultijugador.dart';

List<String> Jugadores = ['BotListo', 'BotAgresivo', 'Jugador'];

//Barajas y Manos de jugadores
List<List<String>> baraja = [];
List<List<String>> CBListo = [];
List<List<String>> CBAgresivo = [];
List<List<String>> CJugador = [];
List<List<String>> CBanca = [];

// Contadores de victorias (estadísticas)
int victoriasJugador = 0;
int victoriasBanca = 0;
int victoriasListo = 0;
int victoriasAgresivo = 0;

//Contadores de partidas
int partidasJugador = 0;
int partidasListo = 0;
int partidasAgresivo = 0;
int partidasBanca = 0;

//Porcentajes de victoria
double porcentajeJugador = victoriasJugador / partidasJugador;
double porcentajeListo = victoriasListo / partidasListo;
double porcentajeAgresivo = victoriasAgresivo / partidasAgresivo;
double porcentajeBanca = victoriasBanca / partidasBanca;

void main() {
  while (true) {
    print("\n==========================================");
    print("     BIENVENIDO AL JUEGO DE BLACKJACK     ");
    print("==========================================");
    print("1. Jugar Partida");
    print("2. Ver Estadísticas");
    print("3. Simular partidas");
    print("4. Partidas Multijugador");
    print("5. Salir");
    stdout.write("Por favor, seleccione una opción: ");

    int opcion = int.tryParse(stdin.readLineSync() ?? '0') ?? 0;

    switch (opcion) {
      case 1:
        JugarPartida();
      case 2:
        finalStats();
      case 3:
        simuladorPartidas();
        break;
      case 4:
        partidasMultijugador();
        return;
      case 5:
        print("¡Gracias por jugar! Hasta pronto.");
        return;
      default:
        print("Opción no válida. Inténtelo de nuevo.");
    }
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
  print("====================================================");
  print(formatearFila("JUGADOR", partidasJugador, victoriasJugador));
  print(formatearFila("BOT LISTO", partidasListo, victoriasListo));
  print(formatearFila("BOT AGRESIVO", partidasAgresivo, victoriasAgresivo));
  print(formatearFila("BANCA", partidasBanca, victoriasBanca));
  print("====================================================");
}

void JugarPartida() {
  while (true) {
    baraja.clear();
    CBListo.clear();
    CBAgresivo.clear();
    CJugador.clear();
    CBanca.clear();
    Jugadores = ['BotListo', 'BotAgresivo', 'Jugador'];

    crearbaraja(baraja);
    barajar(baraja);

    ordenJugadores(Jugadores);

    for (int i = 0; i < 2; i++) {
      for (int j = 0; j < Jugadores.length; j++) {
        String jugadorActual = Jugadores[j];
        print("\nRepartiendo carta a: $jugadorActual");
        extraerCarta(baraja, jugadorActual);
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

    turnos(baraja, Jugadores, CJugador, CBListo, CBAgresivo, CBanca);

    decidirGanador(Jugadores);

    print("\n¿Desea jugar de nuevo? (S / N):");
    String opcion = (stdin.readLineSync() ?? '').trim().toUpperCase();
    if (opcion == 'S' || opcion == 'SI') {
      continue;
    } else {
      print("Volviendo al menú principal");
      return;
    }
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
      baraja.add([numeros[j], simbolos[i]]);
    }
  }
}

void barajar(List<List<String>> barajaDestino) {
  baraja.shuffle();
}

void ordenJugadores(List<String> jugadores) {
  print("\n---- Orden de juego ----");
  jugadores.shuffle();
  jugadores.add('Banca');
  print(jugadores);
}

void extraerCarta(List<List<String>> baraja, String jugadorActual) {
  List<String> cartaActual = baraja[0];
  baraja.removeAt(0);

  if (jugadorActual == 'BotAgresivo') {
    CBAgresivo.add(cartaActual);
    mostrarMano([cartaActual]);
  } else if (jugadorActual == 'BotListo') {
    CBListo.add(cartaActual);
    mostrarMano([cartaActual]);
  } else if (jugadorActual == 'Jugador') {
    CJugador.add(cartaActual);
    mostrarMano([cartaActual]);
  } else if (jugadorActual == 'Banca') {
    CBanca.add(cartaActual);
    mostrarMano([cartaActual]);
  }
}

void turnos(
  List<List<String>> baraja,
  List<String> Jugadores,
  List<List<String>> CJugador,
  List<List<String>> CBListo,
  List<List<String>> CBAgresivo,
  List<List<String>> CBanca,
) {
  for (int i = 0; i < Jugadores.length; i++) {
    String jugadorActual = Jugadores[i];
    if (jugadorActual == 'BotListo') {
      print("\n--- TURNO: BOT LISTO ---");
      mostrarMano(CBListo);
      int puntuacionListo = calcularPuntuacion(CBListo, 'BotListo');
      if (puntuacionListo < 15) {
        print("El Bot Listo pide carta:");
        extraerCarta(baraja, jugadorActual);
      } else {
        print("El Bot Listo se planta con $puntuacionListo puntos.");
      }
    } else if (jugadorActual == 'BotAgresivo') {
      print("\n--- TURNO: BOT AGRESIVO ---");
      mostrarMano(CBAgresivo);
      int puntuacionAgresivo = calcularPuntuacion(CBAgresivo, 'BotAgresivo');
      if (puntuacionAgresivo < 18) {
        print("El Bot Agresivo pide carta:");
        extraerCarta(baraja, jugadorActual);
      } else {
        print("El Bot Agresivo se planta con $puntuacionAgresivo puntos.");
      }
    } else if (jugadorActual == 'Jugador') {
      print("\n--- TU TURNO (JUGADOR) ---");
      mostrarMano(CJugador);
      int puntuacionJugador = calcularPuntuacion(CJugador, 'Jugador');
      print("Tu puntuación actual: $puntuacionJugador");

      try {
        print("¿Desea JUGAR otra carta o PLANTARSE?:");
        String opcion = (stdin.readLineSync() ?? '').trim().toUpperCase();
        if (opcion == "JUGAR") {
          extraerCarta(baraja, jugadorActual);
          print("Tu mano final:");
          mostrarMano(CJugador);
          puntuacionJugador = calcularPuntuacion(CJugador, 'Jugador');
          print("Terminas con una puntuación de $puntuacionJugador");
        } else if (opcion == "PLANTARSE") {
          print("Te plantas con una puntuación de $puntuacionJugador");
        } else {
          print("Opción no reconocida, se toma como plantarse.");
        }
      } on IOException {
        print("Error al leer el dato.");
      }
    } else if (jugadorActual == "Banca") {
      print("\n--- TURNO: BANCA ---");
      mostrarMano(CBanca);
      int puntuacionBanca = calcularPuntuacion(CBanca, 'Banca');
      print("Puntuación inicial de la Banca: $puntuacionBanca");
      if (puntuacionBanca <= 16) {
        print("La Banca pide carta:");
        extraerCarta(baraja, jugadorActual);
      } else {
        print("La Banca se planta.");
      }
    }
  }
}

int calcularPuntuacion(List<List<String>> cartasJugador, String jugador) {
  int puntuacion = 0;

  for (int j = 0; j < cartasJugador.length; j++) {
    String numActual = cartasJugador[j][0];

    if (numActual == 'Q' || numActual == 'J' || numActual == 'K') {
      puntuacion += 10;
    } else if (numActual == 'A' || numActual == '1') {
      if (jugador == 'Jugador') {
        while (true) {
          stdout.write(
            "Has recibido un ${cartasJugador[j][0]}${cartasJugador[j][1]}. ¿Quieres que valga 1 o 10?: ",
          );
          int? valorAs = int.tryParse(stdin.readLineSync() ?? '');

          if (valorAs == 1 || valorAs == 11) {
            puntuacion += valorAs!;
            break;
          } else {
            print("Por favor, escribe únicamente 1 o 11.");
          }
        }
      } else {
        if (puntuacion + 11 <= 21) {
          puntuacion += 11;
        } else {
          puntuacion += 1;
        }
      }
    } else {
      puntuacion += int.parse(numActual);
    }
  }

  return puntuacion;
}

List<String> dibujarCarta(List<String> carta) {
  String numero = carta[0];
  String palo = carta[1];

  String numIzq = numero.padRight(2);
  String numDer = numero.padLeft(2);

  return ["┌─────┐", "| $numIzq  |", "|  $palo  |", "|  $numDer |", "└─────┘"];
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

void decidirGanador(List<String> orden) {
  print("\n==========================================");
  print("                RESULTADO                 ");
  print("==========================================");

  int puntosBanca = calcularPuntuacion(CBanca, 'Banca');
  if (puntosBanca > 21) {
    print("¡La Banca se ha pasado de 21 ($puntosBanca puntos)!");
    puntosBanca = 0;
  }

  int jugadoresVencidosPorBanca = 0;

  for (int i = 0; i < 3; i++) {
    String jugador = orden[i];
    int puntosJugador = 0;

    if (jugador == 'BotListo') {
      puntosJugador = calcularPuntuacion(CBListo, 'BotListo');
    } else if (jugador == 'BotAgresivo') {
      puntosJugador = calcularPuntuacion(CBAgresivo, 'BotAgresivo');
    } else if (jugador == 'Jugador') {
      puntosJugador = calcularPuntuacion(CJugador, 'Jugador');
    }

    if (puntosJugador > 21) {
      print("$jugador pierde por sobrepasar 21 ($puntosJugador puntos)");
      puntosJugador = 0;
    }

    if (puntosJugador > puntosBanca) {
      print("$jugador: \t$puntosJugador puntos \t-> GANA (+1 pt)");
      if (jugador == 'BotListo') victoriasListo += 1;
      partidasListo += 1;
      if (jugador == 'BotAgresivo') victoriasAgresivo += 1;
      partidasAgresivo += 1;
      if (jugador == 'Jugador') victoriasJugador += 1;
      partidasJugador += 1;
    } else {
      print("$jugador: \t$puntosJugador puntos \t-> PIERDE");
      jugadoresVencidosPorBanca++;
    }
  }

  if (jugadoresVencidosPorBanca == 3) {
    victoriasBanca += 3;
    partidasBanca += 3;
    print("BANCA: \t\t$puntosBanca puntos \t-> ¡GANA PARTIDA TRIPLE! (+3 pts)");
  } else {
    print(
      "BANCA: \t\t$puntosBanca puntos \t-> PIERDE (No logró vencer a los 3 jugadores)",
    );
  }
  print("==========================================\n");
}
