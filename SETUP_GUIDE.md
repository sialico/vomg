# 🧠 BRAINROT ISLAND — Guía de Instalación en Roblox Studio

## Descripción del Juego
Brainrot Island es un juego de exploración subacuática para jugadores de 7-12 años.
Los jugadores bucean en el océano que rodea una isla tropical para coleccionar
criaturas meme ("brainrots") de distintas rarezas. El peligro: tiburones y el 
límite de oxígeno de tu tanque.

---

## 📦 Estructura de Archivos

```
src/
├── ServerScriptService/
│   ├── GameManager.server.lua        ← Inicialización del mundo y bases
│   ├── WorldBuilder.server.lua       ← Decoración submarina (corales, algas)
│   ├── PlayerDataService.server.lua  ← Guardado de datos (DataStore)
│   ├── OxygenSystem.server.lua       ← Sistema de oxígeno
│   ├── BrainrotSpawner.server.lua    ← Spawn y recogida de brainrots
│   ├── SharkAI.server.lua            ← IA de tiburones
│   └── MonetizationSystem.server.lua ← Compras Robux y monedas
│
├── ReplicatedStorage/
│   ├── GameConfig.lua                ← Configuración central del juego
│   ├── BrainrotData.lua              ← Datos de los 17 brainrots
│   └── Modules/
│       └── RemoteSetup.lua           ← RemoteEvents y RemoteFunctions
│
├── StarterPlayerScripts/
│   ├── OxygenController.client.lua   ← HUD de oxígeno y efectos visuales
│   ├── CollectionController.client.lua ← Recogida de brainrots (E / táctil)
│   ├── ShopController.client.lua     ← Tienda (Robux + monedas)
│   └── MainHUD.client.lua            ← Monedas, alertas tiburón, colección
│
├── StarterCharacterScripts/
│   └── SwimmingController.client.lua ← Natación 3D bajo el agua
│
└── StarterGui/
    └── LoadingScreen.lua             ← Pantalla de carga animada
```

---

## 🚀 Instalación Paso a Paso

### 1. Abrir Roblox Studio
- Crea un nuevo juego o abre el tuyo existente.
- Ve a **File → Game Settings → Security** y asegúrate de que "Allow HTTP Requests" esté activo (para futuras funciones).

### 2. Configurar el Explorer
En el Explorer panel de Roblox Studio, ubica estas carpetas:
- `ServerScriptService`
- `ReplicatedStorage`
- `StarterPlayer/StarterPlayerScripts`
- `StarterPlayer/StarterCharacterScripts`
- `StarterGui`

### 3. Copiar los Scripts

Para cada archivo `.lua`:

1. Click derecho en la carpeta destino → **Insert Object** → `Script` (server) o `LocalScript` (client)
2. Renombra el script (sin la extensión `.lua` y sin `.server` o `.client`)
3. Copia y pega el contenido del archivo

**Tabla de referencia:**

| Archivo | Destino en Studio | Tipo |
|---------|------------------|------|
| `GameManager.server.lua` | ServerScriptService | Script |
| `WorldBuilder.server.lua` | ServerScriptService | Script |
| `PlayerDataService.server.lua` | ServerScriptService | Script |
| `OxygenSystem.server.lua` | ServerScriptService | Script |
| `BrainrotSpawner.server.lua` | ServerScriptService | Script |
| `SharkAI.server.lua` | ServerScriptService | Script |
| `MonetizationSystem.server.lua` | ServerScriptService | Script |
| `GameConfig.lua` | ReplicatedStorage | ModuleScript |
| `BrainrotData.lua` | ReplicatedStorage | ModuleScript |
| `RemoteSetup.lua` | ReplicatedStorage/Modules* | ModuleScript |
| `OxygenController.client.lua` | StarterPlayerScripts | LocalScript |
| `CollectionController.client.lua` | StarterPlayerScripts | LocalScript |
| `ShopController.client.lua` | StarterPlayerScripts | LocalScript |
| `MainHUD.client.lua` | StarterPlayerScripts | LocalScript |
| `SwimmingController.client.lua` | StarterCharacterScripts | LocalScript |
| `LoadingScreen.lua` | StarterGui | LocalScript |

*Para `RemoteSetup.lua`: Crea una Folder llamada `Modules` dentro de ReplicatedStorage, luego coloca el ModuleScript dentro.

### 4. Configurar DevProducts (Robux)

1. Ve a tu juego en Roblox.com → **Creator Dashboard**
2. Selecciona tu juego → **Monetization** → **Developer Products**
3. Crea estos 4 productos:

| Nombre | Precio sugerido | Descripción |
|--------|----------------|-------------|
| Tanque Pequeño | 25 Robux | +5 min de oxígeno |
| Tanque Mediano | 75 Robux | +15 min de oxígeno |
| Tanque Mega | 150 Robux | Oxígeno infinito 1h |
| Pack de Monedas (500) | 50 Robux | 500 monedas del fondo |

4. Copia los **Product IDs** generados
5. Abre `GameConfig.lua` en Studio y reemplaza los IDs en la sección `GameConfig.Shop.Products`:
   ```lua
   { Id = TU_ID_REAL_AQUÍ, Name = "Tanque Pequeño", ... }
   ```

### 5. Agregar Assets de Modelos (Opcional pero recomendado)

Los scripts actualmente usan formas geométricas de colores como placeholder.
Para agregar modelos 3D reales de los brainrots:

1. Busca o crea modelos en el [Roblox Catalog](https://www.roblox.com/catalog) o Creator Marketplace
2. Carga los modelos a tu cuenta
3. En `BrainrotData.lua`, reemplaza `"rbxassetid://0"` con el Asset ID real:
   ```lua
   ModelId = "rbxassetid://TU_ASSET_ID",
   ```
4. Actualiza `BrainrotSpawner.server.lua` en la función `buildPlaceholderModel` para cargar el modelo real.

### 6. Configurar el Terreno (Recomendado)

El `GameManager.server.lua` genera el mundo con Parts básicas. Para mejores visuales:

1. Usa la herramienta **Terrain** de Roblox Studio
2. Genera agua alrededor de la isla
3. El script detectará automáticamente el nivel Y=0 como superficie del agua

### 7. Probar en Studio

1. Presiona **Play** (F5) para probar en modo local
2. Prueba:
   - Caminar hacia el agua → El HUD de oxígeno aparece
   - Bucear → El overlay azul se activa, el oxígeno baja
   - Acercarse a un brainrot brillante → Aparece el prompt [E]
   - Recoger → Animación y notificación
   - Abrir tienda → Botón izquierdo de la pantalla

### 8. Publicar

1. **File → Publish to Roblox** (o Ctrl+P)
2. Añade la descripción: *"¡Bucea en el océano y colecciona los brainrots más raros! Cuidado con los tiburones y tu tanque de oxígeno..."*
3. Configura la edad mínima: **All Ages** o **7+**
4. Añade thumbnails atractivos con los brainrots brillando bajo el agua

---

## ⚙️ Configuración Rápida

Todos los valores del juego están centralizados en `GameConfig.lua`:

```lua
-- Cambiar duración del oxígeno inicial (segundos):
GameConfig.Oxygen.StartAmount = 120  -- 2 minutos

-- Cambiar cantidad de tiburones:
GameConfig.Sharks.Count = 5

-- Cambiar daño del tiburón:
GameConfig.Sharks.DamageAmount = 25

-- Cambiar máximo de brainrots en el mundo:
GameConfig.Brainrots.MaxSpawned = 40
```

---

## 🎮 Controles

| Acción | Teclado | Móvil |
|--------|---------|-------|
| Moverse | WASD | Joystick |
| Saltar / Subir en agua | Espacio | Botón de salto |
| Bajar bajo el agua | Ctrl | Joystick hacia abajo |
| Recoger brainrot | E | Botón "RECOGER" |
| Abrir tienda | Botón en pantalla | Botón en pantalla |
| Ver colección | Botón en pantalla | Botón en pantalla |

---

## 💰 Economía del Juego

### Monedas (gratis, en el juego)
- Brainrot Común: +5 monedas
- Brainrot Poco Común: +15 monedas
- Brainrot Raro: +40 monedas
- Brainrot Épico: +100 monedas
- Brainrot Legendario: +300 monedas
- Brainrot Mítico: +1,000 monedas

### Monedas se gastan en:
- Recarga rápida de oxígeno (+2 min): 30 monedas
- Señuelo anti-tiburón (60s): 50 monedas
- Radar de brainrots (30s): 40 monedas

### Robux (monetización)
- Tanque Pequeño (+5 min O₂): 25 Robux
- Tanque Mediano (+15 min O₂): 75 Robux
- Tanque Mega (infinito 1h): 150 Robux
- Pack 500 monedas: 50 Robux

---

## 🧠 Los 17 Brainrots

| Nombre | Rareza | % aparición |
|--------|--------|-------------|
| Skibidi Toilet | Común | 45% |
| Sigma Cat | Común | 40% |
| NPC Brain | Común | 38% |
| Ohio Rat | Común | 35% |
| Rizz Lord | Poco Común | 25% |
| Fanum Tax | Poco Común | 22% |
| Brainrot Fish | Poco Común | 20% |
| Gyatt Crab | Raro | 15% |
| Sussy Octopus | Raro | 12% |
| Mewing Shark | Raro | 10% |
| Delulu Dolphin | Épico | 8% |
| Ohio Final Boss | Épico | 6% |
| Ultra Rizz God | Legendario | 4% |
| Sigma King | Legendario | 3% |
| Brainrot God | Mítico | 2% |
| Skibidi Prime | Secreto | 1% (solo profundo) |

---

## 🔒 Seguridad y Moderación

- Todo el juego cumple con las Roblox Community Guidelines
- Sin chat entre jugadores en pantalla
- Contenido apto para 7-12 años
- Sin violencia gráfica (el tiburón hace daño pero no hay sangre)
- Las compras con Robux son transparentes y tienen valor claro

---

## 📧 Soporte

Si encuentras errores, revisa la **Output Console** en Roblox Studio.
Los mensajes del juego tienen prefijo `[GameManager]`, `[OxygenSystem]`, etc.
