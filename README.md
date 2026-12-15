# Marcador de pickleball para Apple Watch

Contador de puntos en español, solo para el reloj. Tocas el equipo que ha ganado la jugada y la app calcula el punto, el segundo saque o el cambio de saque.

Estado: las pruebas de las reglas pasan y la app compila para el simulador. **Pendiente de probar en un reloj** y de la primera subida a TestFlight.

## Cómo está organizado

| Carpeta | Qué hay |
|---|---|
| `Core/` | Reglas del juego y sus pruebas. Empieza a leer por `Partido.swift` y `Estado.swift` |
| `Reloj/Pantallas/` | Lo que se ve, en SwiftUI |
| `Reloj/Servicios/` | Voz, vibración, Salud y guardado |
| `Reloj/Modelo.swift` | Une las reglas con todo lo anterior |
| `project.yml` | Definición del proyecto de Xcode |
| `.github/workflows/` | Compilación en la nube y subida a TestFlight |

## 1. Primera compilación, sin Mac

1. Crea un repositorio vacío en GitHub y sube esta carpeta.
2. En la pestaña **Actions**, mira el resultado de **Pruebas**.

En un repositorio privado, los minutos de macOS gastan cuota más rápido que los de Linux. En uno público son gratis.

## 2. Primera sesión con el Mac

1. Cambia `ID_APP` en `project.yml` por un identificador tuyo.
2. En la carpeta del proyecto, ejecuta `brew install xcodegen` y `xcodegen generate`.
3. Abre `MarcadorPickle.xcodeproj`, elige tu equipo en **Signing & Capabilities** de los dos targets y el esquema **Reloj**.
4. Pruébalo en el simulador y después en tu reloj.

Haz esta sesión antes de usar TestFlight: al instalar la app, Xcode registra tu reloj en la cuenta, y la firma automática lo necesita.

## 3. TestFlight

1. Crea la ficha de la app en App Store Connect, con plataforma iOS y el identificador de `ID_APP`.
2. Crea una clave de API de equipo con rol Admin en **Usuarios y acceso > Integraciones**.
3. Guarda estos secretos en GitHub, en **Settings > Secrets and variables > Actions**:

| Secreto | Valor |
|---|---|
| `APPLE_TEAM_ID` | Identificador de tu equipo de desarrollador |
| `ASC_KEY_ID` | Identificador de la clave |
| `ASC_ISSUER_ID` | Identificador del emisor |
| `ASC_KEY_P8` | Contenido completo del archivo `.p8` |

4. En **Actions**, lanza **Subir a TestFlight** a mano.

No guardes el archivo `.p8` en esta carpeta.

## Reglas incluidas

- Individual y dobles; a 11, 15 o 21, ganando por 2; a un juego o al mejor de 3.
- En dobles se empieza en 0-0-2.
- Cambio de lado entre juegos y, en el decisivo, a los 6, 8 u 11 puntos.
- Puntuación tradicional o *rally*, sin *freeze*.

## Para probar en la pista

- Si se ven bien los números al sol y se acierta al tocar en movimiento.
- Si la voz se oye y no molesta.
- Si la app sigue en pantalla al girar la muñeca.
- Si el entrenamiento aparece en Salud tras pulsar **Guardar partido**.
