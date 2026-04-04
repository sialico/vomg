# 🧠 BRAINROT ISLAND — Guía de Instalación en Roblox Studio

> Guía paso a paso para alguien que **nunca ha usado Roblox Studio**.
> Sigue cada paso en orden exactamente como se describe.

---

## ÍNDICE
1. [Instalar Roblox Studio](#1-instalar-roblox-studio)
2. [Crear un nuevo juego](#2-crear-un-nuevo-juego)
3. [Entender el entorno de Studio](#3-entender-el-entorno-de-studio)
4. [Copiar los scripts al juego](#4-copiar-los-scripts-al-juego)
5. [Verificar la estructura en Explorer](#5-verificar-la-estructura-en-explorer)
6. [Probar el juego en Studio](#6-probar-el-juego-en-studio)
7. [Configurar los DevProducts (Robux)](#7-configurar-los-devproducts-robux)
8. [Publicar el juego](#8-publicar-el-juego)
9. [Lista de verificación final](#9-lista-de-verificacion-final)
10. [Solución de problemas comunes](#10-solucion-de-problemas-comunes)

---

## 1. Instalar Roblox Studio

1. Ve a **https://create.roblox.com**
2. Haz clic en **"Start Creating"** (arriba a la derecha).
3. Si no tienes cuenta Roblox, créala (es gratis).
4. Descarga e instala **Roblox Studio** cuando se te solicite.
5. Abre Roblox Studio e inicia sesión con tu cuenta.

---

## 2. Crear un nuevo juego

1. En la pantalla de inicio de Studio, haz clic en la pestaña **"New"**.
2. Selecciona la plantilla **"Baseplate"** (el cuadrado con suelo gris).
3. Studio se abre con un mundo vacío y un suelo gris.
4. **IMPORTANTE**: Borra el Baseplate:
   - En el panel **Explorer** (derecha), haz clic en `Workspace`.
   - Busca un objeto llamado `Baseplate`.
   - Haz clic derecho → **Delete** (o selecciónalo y presiona `Supr`).
   - También borra `SpawnLocation` si existe.

> El juego genera su propio mundo al hacer Play, así que el Baseplate estorba.

---

## 3. Entender el entorno de Studio

Roblox Studio tiene estos paneles principales:

```
┌─────────────┬──────────────────────┬──────────────┐
│  Explorer   │   Viewport (vista 3D)│  Properties  │
│  (árbol de  │                      │  (propiedades│
│   objetos)  │                      │  del objeto) │
└─────────────┴──────────────────────┴──────────────┘
                    Output (consola)
```

- **Explorer**: muestra todos los objetos del juego en árbol.
- **Properties**: muestra las propiedades del objeto seleccionado.
- **Output**: muestra mensajes de depuración (errores en rojo, prints en gris).

Si no ves algún panel: menú **View** → actívalo.

---

## 4. Copiar los scripts al juego

### Estructura que debes crear en Explorer

```
ServerScriptService
├── 00_GameManager          ← Script (server)
├── WorldBuilder            ← Script (server)
├── PlayerDataService       ← Script (server)
├── OxygenSystem            ← Script (server)
├── BrainrotSpawner         ← Script (server)
├── SharkAI                 ← Script (server)
└── MonetizationSystem      ← Script (server)

ReplicatedStorage
├── GameConfig              ← ModuleScript
├── BrainrotData            ← ModuleScript
└── Modules
    └── RemoteSetup         ← ModuleScript

StarterPlayer
└── StarterPlayerScripts
    ├── OxygenController    ← LocalScript
    ├── CollectionController← LocalScript
    ├── ShopController      ← LocalScript
    └── MainHUD             ← LocalScript

StarterPlayer
└── StarterCharacterScripts
    └── SwimmingController  ← LocalScript

StarterGui
└── LoadingScreen           ← LocalScript
```

---

### Cómo insertar cada script

#### A) Scripts del servidor (ServerScriptService)

Cada archivo `.server.lua` del repositorio va aquí como un **Script** (no LocalScript).

**Para cada uno, haz esto:**

1. En el Explorer, haz clic derecho en **`ServerScriptService`**.
2. Selecciona **"Insert Object"** → busca **"Script"** → haz clic en él.
3. Aparece un objeto `Script` con nombre genérico. Haz clic en el nombre → renómbralo.
4. Haz doble clic en el Script para abrir el editor de código.
5. **Selecciona todo** el código que hay (`Ctrl+A`) → **bórralo**.
6. Pega (`Ctrl+V`) el contenido del archivo correspondiente de este repositorio.
7. Cierra la pestaña del editor (el cambio se guarda automáticamente).

**Tabla de nombres exactos:**

| Archivo en el repo | Nombre en Studio | Tipo |
|--------------------|-----------------|------|
| `00_GameManager.server.lua` | `00_GameManager` | Script |
| `WorldBuilder.server.lua` | `WorldBuilder` | Script |
| `PlayerDataService.server.lua` | `PlayerDataService` | Script |
| `OxygenSystem.server.lua` | `OxygenSystem` | Script |
| `BrainrotSpawner.server.lua` | `BrainrotSpawner` | Script |
| `SharkAI.server.lua` | `SharkAI` | Script |
| `MonetizationSystem.server.lua` | `MonetizationSystem` | Script |

> ⚠ **Importante**: El script `00_GameManager` DEBE llamarse exactamente `00_GameManager`
> (con los dos ceros al inicio). Roblox ejecuta los scripts en orden alfabético dentro
> de ServerScriptService; el "00_" garantiza que corra primero.

---

#### B) Módulos compartidos (ReplicatedStorage)

Los archivos `.lua` sin `.server` ni `.client` van en **ReplicatedStorage** como **ModuleScript**.

1. Haz clic derecho en **`ReplicatedStorage`** → **"Insert Object"** → **"ModuleScript"**.
2. Renómbralo y pega el contenido.

Para `RemoteSetup.lua` necesitas crear primero una carpeta:

1. Clic derecho en `ReplicatedStorage` → **"Insert Object"** → **"Folder"**.
2. Renómbrala `Modules`.
3. Clic derecho en `Modules` → **"Insert Object"** → **"ModuleScript"**.
4. Renómbralo `RemoteSetup` y pega el contenido de `RemoteSetup.lua`.

**Tabla:**

| Archivo en el repo | Ubicación en Studio | Nombre | Tipo |
|--------------------|---------------------|--------|------|
| `GameConfig.lua` | ReplicatedStorage | `GameConfig` | ModuleScript |
| `BrainrotData.lua` | ReplicatedStorage | `BrainrotData` | ModuleScript |
| `RemoteSetup.lua` | ReplicatedStorage/Modules | `RemoteSetup` | ModuleScript |

---

#### C) Scripts del cliente (StarterPlayerScripts)

Estos archivos `.client.lua` van en `StarterPlayer → StarterPlayerScripts` como **LocalScript**.

1. En Explorer, expande **`StarterPlayer`**.
2. Haz clic derecho en **`StarterPlayerScripts`** → **"Insert Object"** → **"LocalScript"**.
3. Renómbralo y pega el contenido.

| Archivo en el repo | Nombre en Studio |
|--------------------|-----------------|
| `OxygenController.client.lua` | `OxygenController` |
| `CollectionController.client.lua` | `CollectionController` |
| `ShopController.client.lua` | `ShopController` |
| `MainHUD.client.lua` | `MainHUD` |

---

#### D) Script del personaje (StarterCharacterScripts)

1. Expande **`StarterPlayer`**.
2. Haz clic derecho en **`StarterCharacterScripts`** → **"Insert Object"** → **"LocalScript"**.
3. Nómbralo `SwimmingController`.
4. Pega el contenido de `SwimmingController.client.lua`.

---

#### E) Pantalla de carga (StarterGui)

1. Haz clic derecho en **`StarterGui`** → **"Insert Object"** → **"LocalScript"**.
2. Nómbralo `LoadingScreen`.
3. Pega el contenido de `LoadingScreen.lua`.

---

## 5. Verificar la estructura en Explorer

Tu Explorer debe verse exactamente así (usa esto como checklist):

```
Workspace
  └── (vacío, el juego construye el mundo en runtime)

ServerScriptService
  ├── 00_GameManager         ← Script ✓
  ├── BrainrotSpawner        ← Script ✓
  ├── MonetizationSystem     ← Script ✓
  ├── OxygenSystem           ← Script ✓
  ├── PlayerDataService      ← Script ✓
  ├── SharkAI                ← Script ✓
  └── WorldBuilder           ← Script ✓

ReplicatedStorage
  ├── BrainrotData           ← ModuleScript ✓
  ├── GameConfig             ← ModuleScript ✓
  └── Modules                ← Folder ✓
      └── RemoteSetup        ← ModuleScript ✓

StarterPlayer
  ├── StarterCharacterScripts
  │   └── SwimmingController ← LocalScript ✓
  └── StarterPlayerScripts
      ├── CollectionController ← LocalScript ✓
      ├── MainHUD              ← LocalScript ✓
      ├── OxygenController     ← LocalScript ✓
      └── ShopController       ← LocalScript ✓

StarterGui
  └── LoadingScreen          ← LocalScript ✓
```

> Si algún objeto tiene el ícono equivocado (Script vs LocalScript vs ModuleScript),
> bórralo y créalo de nuevo con el tipo correcto.

---

## 6. Probar el juego en Studio

1. Presiona el botón **▶ Play** (barra superior) o la tecla **F5**.
2. Espera 5-10 segundos a que el mundo se construya.
3. Deberías ver:
   - ✅ Una isla verde con colinas
   - ✅ Playa de arena alrededor
   - ✅ Agua azul semitransparente
   - ✅ Palmeras, sombrillas, mesas, toallas
   - ✅ Un muelle de madera donde aparece tu personaje
   - ✅ HUD con barra de oxígeno al entrar al agua
   - ✅ Brainrots brillantes bajo el agua (esferas de colores con nombre)
   - ✅ Tiburones patrullando

4. Revisa el panel **Output** (menú View → Output si no está visible).
   - Deberías ver mensajes como:
     ```
     [00_GameManager] ✅ Brainrot Island iniciando...
     [00_GameManager] 🌍 Mundo construido
     [WorldBuilder] ✅ Mundo decorado (superficie + fondo marino)
     ```
   - **Sin líneas rojas de error**.

5. Presiona **F9** (o menú Test → Stop) para detener la prueba.

---

## 7. Configurar los DevProducts (Robux)

Los DevProducts son los artículos que se compran con Robux en la tienda del juego.
Por ahora el juego usa IDs de ejemplo; debes reemplazarlos con los reales.

### Paso 1: Publicar el juego primero (versión borrador)

Antes de crear DevProducts, el juego debe existir en Roblox:

1. Menú **File** → **Publish to Roblox As...**
2. Ponle un nombre: `Brainrot Island`
3. Descripción: `¡Bucea y colecciona los brainrots más raros del fondo del mar!`
4. Selecciona **Public** o **Private** (puedes dejarlo privado para pruebas).
5. Haz clic en **Create** (o **Save**).

### Paso 2: Crear los DevProducts

1. Ve a **https://create.roblox.com**
2. Haz clic en tu juego **Brainrot Island** → pestaña **"Monetization"**.
3. Haz clic en **"Developer Products"** → **"Create a Developer Product"**.
4. Crea estos 4 productos:

| Nombre | Descripción | Precio sugerido |
|--------|-------------|----------------|
| Tanque Pequeño | +5 minutos de oxígeno | 25 Robux |
| Tanque Mediano | +15 minutos de oxígeno | 75 Robux |
| Tanque Mega | Oxígeno infinito por 1 hora | 150 Robux |
| Pack de Monedas 500 | 500 monedas del juego | 50 Robux |

5. Al crear cada producto, Roblox le asigna un **Product ID** numérico.
   Cópialo (lo verás en la página de cada producto).

### Paso 3: Actualizar los IDs en GameConfig.lua

1. En Studio, abre el ModuleScript **`GameConfig`** (en ReplicatedStorage).
2. Busca la sección `GameConfig.Shop.Products`.
3. Reemplaza cada `Id = 1234560001` con el ID real de tu producto:

```lua
GameConfig.Shop = {
    Products = {
        {
            Id = 123456789,   -- ← TU ID REAL del "Tanque Pequeño"
            Name = "Tanque Pequeño",
            ...
        },
        {
            Id = 123456790,   -- ← TU ID REAL del "Tanque Mediano"
            ...
        },
        -- etc.
    },
}
```

4. Guarda con **Ctrl+S** y re-publica el juego.

> ⚠ **Mientras no tengas IDs reales**: Los botones de Robux mostrarán error al presionarlos,
> pero el juego **no se rompe**. Los productos con monedas de juego funcionan sin IDs.

---

## 8. Publicar el juego

### Primera publicación

1. Menú **File** → **Publish to Roblox** (o **Ctrl+P**).
2. Si es la primera vez, selecciona **"Publish to Roblox As..."** y rellena:
   - **Name**: `Brainrot Island`
   - **Description**: `¡Bucea en el océano y colecciona los brainrots más raros! Cuidado con los tiburones y tu tanque de oxígeno. ¿Puedes llenar tu base completa?`
   - **Genre**: `Adventure`
   - **Devices**: activa Ordenador, Tablet, Teléfono.
   - **Audience**: `All Ages`.

3. Haz clic en **Create**.

### Hacer el juego público

1. En **https://create.roblox.com**, abre tu juego.
2. Pestaña **"Settings"** → **"Privacy"** → cambia a **"Public"**.
3. ¡Tu juego ya está en línea!

### Actualizar el juego después de cambios

Cada vez que hagas cambios en Studio:
1. Presiona **Ctrl+P** (o File → Publish to Roblox).
2. Los cambios se publican automáticamente a la versión activa.

---

## 9. Lista de verificación final

Antes de publicar, verifica estos puntos haciendo Play en Studio:

- [ ] La isla es visible desde el inicio (no hay baseplate vacío)
- [ ] Hay palmeras, sombrillas y muelle visibles en la superficie
- [ ] Al caminar hacia el mar y bajar a Y<0, aparece el HUD de oxígeno azul
- [ ] El oxígeno baja bajo el agua y sube al volver a la superficie
- [ ] Se ven brainrots brillantes bajo el agua
- [ ] Al acercarse a un brainrot (bajo el agua), aparece el prompt `[E] Recoger`
- [ ] Al presionar E, el brainrot desaparece y aparece notificación con rareza
- [ ] El contador de monedas sube al recoger
- [ ] El botón de tienda (izquierda) abre el panel con pestañas
- [ ] Los tiburones se mueven (sin partes volando)
- [ ] Los pedestales de la base son altares de 2 niveles con columnas
- [ ] En el Output no hay líneas rojas de error al arrancar

---

## 10. Solución de problemas comunes

### "El mundo no se genera / todo está vacío"
- Verifica que `00_GameManager` esté en **ServerScriptService** (no en otro lugar).
- Verifica que el nombre sea exactamente `00_GameManager` (con dos ceros).
- Revisa el Output por errores rojos.

### "Error: attempt to index nil value 'RemoteEvents'"
- Significa que `00_GameManager` no corrió primero y los RemoteEvents no existen.
- Solución: confirma el nombre `00_GameManager` (alfabéticamente primero).

### "Error en BrainrotData o GameConfig"
- Verifica que sean **ModuleScript** (no Script ni LocalScript).
- Verifica que estén en **ReplicatedStorage** directamente.

### "SwimmingController no funciona / el personaje se hunde"
- Verifica que esté en `StarterCharacterScripts` (no en `StarterPlayerScripts`).
- Verifica que sea **LocalScript**.

### "La tienda muestra error al comprar con Robux"
- Es normal si los DevProduct IDs son placeholders.
- Configura los IDs reales siguiendo la Sección 7.

### "DataStore no guarda"
- En Roblox Studio, el DataStore requiere estar publicado y tener la opción de acceso habilitada.
- Menú **File** → **Game Settings** → **Security** → activa **"Enable Studio Access to API Services"**.

### "No veo el panel Output"
- Menú **View** → **Output** (o `Alt+F2`).

---

## Resumen de archivos del repositorio

```
src/
├── ReplicatedStorage/
│   ├── GameConfig.lua          → ModuleScript en ReplicatedStorage
│   ├── BrainrotData.lua        → ModuleScript en ReplicatedStorage
│   └── Modules/
│       └── RemoteSetup.lua     → ModuleScript en ReplicatedStorage/Modules
├── ServerScriptService/
│   ├── 00_GameManager.server.lua    → Script en ServerScriptService
│   ├── WorldBuilder.server.lua      → Script en ServerScriptService
│   ├── PlayerDataService.server.lua → Script en ServerScriptService
│   ├── OxygenSystem.server.lua      → Script en ServerScriptService
│   ├── BrainrotSpawner.server.lua   → Script en ServerScriptService
│   ├── SharkAI.server.lua           → Script en ServerScriptService
│   └── MonetizationSystem.server.lua→ Script en ServerScriptService
├── StarterPlayerScripts/
│   ├── OxygenController.client.lua  → LocalScript en StarterPlayerScripts
│   ├── CollectionController.client.lua → LocalScript en StarterPlayerScripts
│   ├── ShopController.client.lua    → LocalScript en StarterPlayerScripts
│   └── MainHUD.client.lua           → LocalScript en StarterPlayerScripts
├── StarterCharacterScripts/
│   └── SwimmingController.client.lua → LocalScript en StarterCharacterScripts
└── StarterGui/
    └── LoadingScreen.lua            → LocalScript en StarterGui
```

---

*Brainrot Island — Roblox Studio Setup Guide*
