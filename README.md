# Rofi Dracula KDE 6

Este proyecto reúne una configuración lista para usar de Rofi en KDE Plasma 6 con un estilo visual Dracula, soporte para iconos de aplicaciones, fuentes modernas y un instalador interactivo pensado para usuarios de Linux que no tienen experiencia previa.

![Vista previa del tema Dracula aplicado a Rofi](assets/resultado-final.png)

## ¿Qué incluye este proyecto?

- Un tema Dracula para Rofi con apariencia moderna y limpia.
- Un instalador en modo script con menú interactivo.
- Soporte para seleccionar entre varios estilos visuales.
- Configuración para que Rofi muestre iconos de aplicaciones.
- Instalación guiada de fuentes recomendadas.
- Copias de seguridad automáticas de la configuración antes de cambiarla.
- Instrucciones detalladas para integrar el lanzador con KDE Plasma 6.

## Estructura del proyecto

- `scripts/rofi-dracula-manager.sh`: instalador y gestor principal.
- `scripts/install.sh`: wrapper simple para lanzar el instalador.
- `config.rasi`: plantilla de configuración base de Rofi.
- `themes/`: archivos `.rasi` con estilos Dracula disponibles.
- `assets/`: recursos y capturas del proyecto.
- `manual/`: documentación visual del proyecto en navegador.
- `manual/index.html`, `manual/styles.css` y `manual/script.js`: interfaz web del sitio de documentación.

## Requisitos

- KDE Plasma 6 o una sesión compatible con Wayland.
- Un sistema Linux basado en Arch, CachyOS, EndeavourOS, Debian/Ubuntu o Fedora.
- Un usuario normal, no root.

## Instalación rápida

1. Clona el repositorio:

```bash
git clone https://github.com/tu-usuario/rofi-dracula-kde6.git
cd rofi-dracula-kde6
```

2. Da permisos de ejecución al instalador:

```bash
chmod +x scripts/install.sh scripts/rofi-dracula-manager.sh
```

3. Ejecuta el instalador como usuario normal:

```bash
./scripts/install.sh
```

> No uses sudo para ejecutar el script principal. El programa solicitará sudo solo cuando necesite instalar paquetes del sistema.

## Menú del instalador

Al arrancar verás un menú interactivo con estas opciones:

1. Instalar dependencias y fuentes
   - Instala Rofi.
   - Instala paquetes recomendados para iconos de aplicaciones.
   - Instala fuentes como JetBrains Mono.

2. Aplicar un estilo Dracula
   - Te permite elegir entre varios temas predefinidos.
   - Configura el tema de iconos.
   - Escribe la configuración de Rofi en `~/.config/rofi/`.

3. Crear acceso de KDE para rofi
   - Genera un archivo `.desktop` útil para abrir el lanzador desde KDE.

4. Restaurar copia de seguridad
   - Reemplaza la configuración actual con una copia previa.

5. Mostrar ayuda de KDE
   - Muestra los pasos para asignar un atajo global.

6. Probar el lanzador
   - Abre `rofi -show drun` para verificar el funcionamiento.

## Estilos disponibles

El proyecto incluye varios archivos de tema en la carpeta `themes/`:

- `dracula-grid`: diseño centrado, cuadrícula y aspecto muy visual.
- `dracula-compact`: versión más compacta y rápida.
- `dracula-minimal`: estilo limpio y reducido.
- `dracula-fullscreen`: versión más amplia para pantallas grandes.

## Qué se instala automáticamente

El instalador intenta dejar preparado el sistema para que puedas ver iconos en Rofi:

- Paquetes de Rofi.
- Temas de iconos como Breeze, Papirus o Adwaita.
- Fuentes JetBrains Mono.
- Configuración de Rofi en `~/.config/rofi/`.

## Configuración manual (si lo deseas)

Si prefieres hacerlo a mano, puedes copiar los archivos manualmente:

```bash
mkdir -p ~/.config/rofi
cp config.rasi ~/.config/rofi/config.rasi
cp themes/dracula-grid.rasi ~/.config/rofi/dracula-grid.rasi
```

Luego prueba:

```bash
rofi -show drun
```

## Integración con KDE Plasma 6

Para tener el lanzador accesible con un atajo global, sigue estos pasos:

1. Abre Preferencias del sistema.
2. Entra en Teclado → Atajos.
3. Añade un nuevo atajo de tipo Comando o script.
4. Nombra el atajo como `Rofi Launcher`.
5. En el comando escribe:

```bash
rofi -show drun
```

6. Asigna `Meta + Espacio`.
7. Guarda los cambios.

También puedes usar el acceso creado por el instalador en:

```bash
~/.local/share/applications/rofi-launcher.desktop
```

## Uso diario

Una vez instalado, puedes lanzar el menú con:

```bash
rofi -show drun
```

Si quieres que aparezca mejor en Wayland, asegúrate de usar una sesión que soporte Rofi correctamente y de contar con iconos instalados en el sistema.

## Copias de seguridad

Antes de aplicar un nuevo tema, el script crea una copia en:

```bash
~/.local/state/rofi-dracula-kde6/backups/
```

Puedes restaurar una copia desde el menú del instalador en cualquier momento.

## Solución de problemas

### No aparecen aplicaciones

Prueba:

```bash
rofi -show drun
```

### No aparecen iconos

Comprueba que el tema de iconos exista y que la configuración quede así:

```bash
cat ~/.config/rofi/config.rasi
```

### El atajo global no funciona

Verifica que el comando sea exactamente:

```bash
rofi -show drun
```

Y que no exista un conflicto con KRunner.

## Créditos

Este proyecto está pensado para la comunidad de Linux, especialmente para usuarios de KDE Plasma 6 y Wayland que quieren una experiencia visual más limpia y atractiva con Rofi.

## Abrir la documentación web

Puedes abrir la documentación web del proyecto desde su carpeta dedicada:

```bash
xdg-open manual/index.html
```
