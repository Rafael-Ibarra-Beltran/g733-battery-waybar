# Batería G733 para Waybar

Módulo para Waybar (Hyprland) que muestra en todo momento el porcentaje de batería del headset inalámbrico **Logitech G733**.

![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue)
![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-58e1ff?logo=hyprland&logoColor=white)
![Waybar](https://img.shields.io/badge/Waybar-m%C3%B3dulo%20custom-5e81ac)
![Python 3](https://img.shields.io/badge/Python-3-3776ab?logo=python&logoColor=white)
![Linux](https://img.shields.io/badge/plataforma-Linux-fcc624?logo=linux&logoColor=black)

![Módulo en la barra de Waybar](docs/images/panel.svg)

## Tabla de contenidos

- [Descripción](#descripción)
- [Características](#características)
- [Stack tecnológico](#stack-tecnológico)
- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [Uso](#uso)
- [Cómo funciona](#cómo-funciona)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Solución de problemas](#solución-de-problemas)
- [Desinstalación](#desinstalación)
- [Créditos](#créditos)
- [Licencia](#licencia)

## Descripción

> **Proyecto personal.** Hice este módulo para mi propio equipo: CachyOS con Hyprland y mi headset **Logitech G733**. Solo lo he probado en ese entorno y con ese periférico. Es la versión para Hyprland de mi widget de KDE Plasma, [g733-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/g733-battery-plasmoid): uso los dos escritorios y en cada uno tengo el suyo. Para mi mouse, el Ajazz AJ159, hice otro módulo aparte: [aj159-battery-waybar](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-waybar).

Logitech solo ofrece G HUB, su software para ver la batería del G733, en Windows y macOS. En Linux no hay una forma integrada de saber cuánta batería le queda al headset.

Este proyecto añade a Waybar un módulo que lee el estado de la batería directamente del receptor USB inalámbrico y lo muestra en la barra. Funciona igual que el plasmoide: el mismo lector, la misma información y un panel de detalle al hacer clic. No necesita servicios en segundo plano: Waybar arranca el módulo con la barra y lo detiene con ella.

## Características

- **Porcentaje siempre visible** en la barra, sin pasar el cursor por encima.
- **Estado de carga:** ⚡ mientras carga y 🔌 cuando el cable está conectado pero ya no carga (batería llena).
- **Aviso de batería baja:** por debajo del 15 % aparecen un ícono rojo y el número en rojo, sin notificaciones.
- **Porcentaje igual al de G HUB**, calculado con la curva de batería del G733 que usa G HUB.
- **Panel de detalle** al hacer clic, con el estado, el voltaje, la hora de la última lectura y un botón **Refrescar**. Se cierra con un clic fuera del panel o con Esc.
- **Tooltip** con el estado y la hora de la última lectura.
- **Lectura cada 60 segundos.**
- **Una sola lectura para todas las barras:** con varios monitores, las barras comparten la lectura en vez de consultar cada una el receptor.
- **Comparte la última lectura con el plasmoide**, así que el porcentaje que se muestra mientras carga se conserva al cambiar entre Plasma y Hyprland.
- **Pocas dependencias:** Python 3 con su biblioteca estándar. El panel de detalle usa además GTK 4 y gtk4-layer-shell.

![Estados del módulo en la barra](docs/images/states.svg)

![Panel de detalle](docs/images/popup.svg)

## Stack tecnológico

| Componente | Tecnología |
|------------|------------|
| Módulo de la barra | Waybar, módulo `custom` en modo continuo (`return-type: json`, Pango markup) · Python 3 |
| Panel de detalle | Python 3 · GTK 4 (PyGObject) · gtk4-layer-shell · `hyprctl` para colocarlo junto al clic |
| Lector de batería | Python 3, solo biblioteca estándar · HID++ sobre `/dev/hidraw*` |
| Permisos | Regla udev con `TAG+="uaccess"` |
| Instalación | `install.sh` (copia a `~/.local/share/g733-battery-waybar`) |

## Requisitos

- Hyprland y Waybar.
- Python 3.
- Para el panel de detalle: `python-gobject`, `gtk4` y `gtk4-layer-shell`. En Arch: `sudo pacman -S python-gobject gtk4 gtk4-layer-shell`.
- Una Nerd Font en la barra (el ícono del headset es un glifo Nerd Font) y una fuente de emoji para ⚡ y 🔌.
- Headset Logitech G733 con su receptor USB (`046d:0afe`; también reconoce `046d:0ab5` y `046d:0b1f`).

## Instalación

1. Clona el repositorio:

   ```sh
   git clone https://github.com/Rafael-Ibarra-Beltran/g733-battery-waybar.git
   cd g733-battery-waybar
   ```

2. Instala la regla udev para que tu usuario pueda leer el receptor sin `sudo` (solo una vez). Es la misma regla que la de g733-battery-plasmoid: si ya la instalaste, sáltate este paso.

   ```sh
   sudo install -m644 udev/70-g733-battery.rules /etc/udev/rules.d/
   sudo udevadm control --reload
   sudo udevadm trigger
   ```

3. Comprueba que el lector funciona:

   ```sh
   python3 src/g733-battery
   ```

   Debe imprimir algo como:

   ```json
   {"status": "ok", "state": "discharging", "voltage_mv": 3801, "battery": 82, "cable": false, "error": null}
   ```

4. Instala el módulo:

   ```sh
   ./install.sh
   ```

5. Añade el módulo a Waybar. En `~/.config/waybar/config.jsonc`, añade `"custom/g733"` a `modules-right` (por ejemplo, antes de `"tray"`) y pega el bloque de [`waybar/config.jsonc`](waybar/config.jsonc). Si quieres que se vea como un botón de la barra, copia también [`waybar/style.css`](waybar/style.css) en `~/.config/waybar/style.css` y ajústalo a tu tema.

6. Recarga Waybar:

   ```sh
   pkill -SIGUSR2 waybar
   ```

Para actualizar a una versión nueva, ejecuta `./install.sh` otra vez y recarga Waybar.

## Uso

| Barra | Significado |
|-------|-------------|
| `82%` | Descargando (en uso) |
| `⚡45%` | Cargando |
| `🔌100%` | Cable conectado, batería llena |
| `🔌 —` | Cable conectado, headset apagado |
| ícono rojo + `12%` | Batería baja (menos del 15 %) |
| `—` | Headset apagado, fuera de alcance o receptor desconectado |

Al hacer clic en el módulo se abre el panel de detalle. **Refrescar** hace una lectura inmediata. Un clic fuera del panel (también sobre el propio módulo) o Esc lo cierran.

Al conectar el cable con la batería ya llena, el headset carga un par de minutos (⚡) antes de volver a decir que está lleno (🔌100%). Es el comportamiento normal del headset.

Para cambiar el aspecto desde `style.css`, el módulo (`#custom-g733`) lleva las clases `connected` o `disconnected`, `charging`, `powered` y `low`. El panel de detalle usa la paleta Nord y se puede afinar con reglas de Hyprland sobre el namespace `g733-battery-popup`.

## Cómo funciona

```
Waybar ──(exec)──▶ g733-waybar ──(cada 60 s)──▶ g733-battery (Python) ──▶ /dev/hidrawN (receptor) ──▶ headset
  ▲                    │   │
  └── JSON por línea ──┘   └──▶ $XDG_RUNTIME_DIR/g733-battery-waybar/state.json ──▶ g733-popup (clic)
```

1. Waybar arranca `src/g733-waybar` al crear la barra y lo deja corriendo (módulo `custom` en modo continuo).
2. Cada 60 segundos, `g733-waybar` ejecuta `src/g733-battery`, el mismo lector del plasmoide.
3. El lector busca en `/sys/class/hidraw` la interfaz del receptor que habla HID++ (Usage Page `0xff43`), envía la petición de batería, interpreta la respuesta e imprime una línea JSON.
4. `g733-waybar` interpreta ese JSON igual que el `main.qml` del plasmoide y escribe para Waybar una línea JSON con el texto, el tooltip y las clases. También guarda el estado en `$XDG_RUNTIME_DIR/g733-battery-waybar/state.json`.
5. Al hacer clic, Waybar abre `src/g733-popup`, que muestra ese estado. **Refrescar** envía `SIGUSR1` a `g733-waybar` para que lea en ese momento.

Con dos monitores, Waybar crea una barra por monitor y cada una arranca su propio `g733-waybar`. Las dos instancias se turnan con un `flock`, y la segunda usa la lectura que la primera acaba de hacer, así que el receptor recibe una sola consulta.

El cable de carga se detecta porque, mientras está conectado, aparece el dispositivo USB `046d:0aff` ("G733 Gaming Headset Battery Charger").

### Protocolo

Se envía al receptor el reporte HID++ largo `11 ff 08 0a` seguido de 16 bytes en cero. La respuesta tiene esta forma:

| Byte | Significado |
|------|-------------|
| `d[2]` | `0x08`; `0xff` = headset apagado o fuera de alcance |
| `d[4..5]` | Voltaje de la batería en mV (big-endian) |
| `d[6]` | `1` descargando, `3` cargando, `7` llena |

### Estimación del porcentaje

El headset no informa un porcentaje: solo el voltaje y si está descargando, cargando o lleno. El porcentaje se estima así:

- **Llena:** 100 %.
- **Descargando:** curva de descarga del G733 que usa G HUB, tomada de su archivo `battery_0afe.xml` (en `C:\ProgramData\LGHUB\depots\<n>\g733_0afe\`). Esa curva relaciona el voltaje con la energía descargada (3122 mWh en total), y el porcentaje es la energía que queda. Comparado con G HUB: 3766 mV → 49 %, y G HUB marcó 51 %.
- **Cargando:** se muestra la última lectura hasta que el headset informa "llena". Mientras carga, el voltaje se queda casi fijo en ~3.99 V entre el 7 % y el 100 % (según la curva de carga del mismo archivo), así que no indica cuánto lleva.

La última lectura se guarda en `~/.local/state/g733-battery/state.json`, el mismo archivo que usa el plasmoide.

> **¿Por qué no HeadsetControl?** Con el G733, [HeadsetControl](https://github.com/Sapd/HeadsetControl) solo reconoce el estado "cargando": una batería llena aparece igual que una que se descarga. Además usa una curva de voltaje genérica que muestra alrededor de un 68 % con el headset lleno.

## Estructura del proyecto

```
g733-battery-waybar/
├── src/
│   ├── g733-battery             # Lector de batería (Python, el mismo del plasmoide)
│   ├── g733-waybar              # Módulo de Waybar (Python)
│   └── g733-popup               # Panel de detalle (GTK 4 + gtk4-layer-shell)
├── waybar/
│   ├── config.jsonc             # Bloque para la config de Waybar
│   └── style.css                # Estilos opcionales
├── udev/70-g733-battery.rules   # Permiso de acceso al receptor
├── docs/images/                 # Imágenes del README
├── install.sh                   # Instala o actualiza el módulo
└── LICENSE
```

## Solución de problemas

| Síntoma | Solución |
|---------|----------|
| "Sin permiso: instala la regla udev" | Instala la regla (paso 2 de la instalación) y desconecta y vuelve a conectar el receptor. |
| "Receptor no encontrado" | Comprueba que el receptor está conectado: `lsusb \| grep 046d:0afe`. |
| `—` con el headset encendido | Acércalo al receptor y pulsa **Refrescar**. |
| El módulo no aparece en la barra | Comprueba que `"custom/g733"` está en `modules-right` y ejecuta `~/.local/share/g733-battery-waybar/g733-waybar --once` para ver su salida. |
| El ícono sale como un cuadro | La fuente de la barra no es una Nerd Font. |
| El clic no abre el panel | Ejecuta `~/.local/share/g733-battery-waybar/g733-popup` en una terminal para ver el error. Lo normal es que falte `gtk4-layer-shell`. |
| El módulo no cambia tras `./install.sh` | Recarga Waybar: `pkill -SIGUSR2 waybar`. |
| El porcentaje no coincide con G HUB | Puede haber 1-2 puntos de diferencia por el ruido del voltaje. Mientras carga, el módulo muestra la última lectura y no el avance de la carga. |

Para depurar, `python3 src/g733-battery --raw` imprime además en stderr los bytes de la respuesta.

## Desinstalación

Quita `"custom/g733"` y su bloque de la config de Waybar, recárgalo con `pkill -SIGUSR2 waybar` y borra los archivos instalados:

```sh
rm -r ~/.local/share/g733-battery-waybar
```

Si tampoco usas g733-battery-plasmoid, borra también la regla udev y la última lectura guardada:

```sh
sudo rm /etc/udev/rules.d/70-g733-battery.rules
rm -r ~/.local/state/g733-battery
```

## Créditos

- [g933-utils](https://github.com/ashkitten/g933-utils) (MIT, Copyright (c) 2019 ash lea): significado de los estados de batería y curvas de voltaje medidas.
- Logitech G HUB: los puntos de la curva de descarga del G733 (`battery_0afe.xml`). El archivo no se incluye en este repositorio.
- [HeadsetControl](https://github.com/Sapd/HeadsetControl): referencia de la petición HID++ para la familia G633/G933/G733.

Logitech y G733 son marcas de Logitech. Este proyecto no está afiliado a Logitech.

## Licencia

Distribuido bajo la licencia MIT. Consulta [LICENSE](LICENSE).
