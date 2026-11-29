# Sistema de diseño de KitSana

La paleta sale del mockup de Figma y se ajustó solo donde era necesario para cumplir **WCAG 2.2 nivel AA**.

## Paleta (`lib/core/palette.dart`)

| Token | Valor | Origen / uso |
| :--- | :--- | :--- |
| `fondo` | `#DCE7F0` | Mockup. Fondo de pantallas |
| `fondoSecundario` | `#EAF5FF` | Mockup. Chips, tarjetas suaves, pistas de progreso |
| `marino` | `#002B4D` | Mockup. Texto principal, encabezados, pantalla de emergencia |
| `marinoClaro` | `#0B4373` | Nuevo. Segundo tono de los degradados marino |
| `celeste` | `#8ACAFF` | Mockup. Botón primario, indicador de navegación |
| `azul` | `#176AA6` | Mockup. Acentos, iconos, progreso |
| `azulOscuro` | `#0F5489` | Nuevo. Enlaces y etiquetas activas (más contraste) |
| `gris` | `#4A6579` | Ajustado. Texto secundario (el gris del mockup no cumplía AA) |
| `bordeInput` | `#5F7B91` | Ajustado. Borde de campos (componentes >= 3:1) |
| `rojo` / `naranja` / `verde` | `#C42B1C` / `#A5470A` / `#0B6B33` | Estados; oscurecidos lo mínimo para AA |
| `dorado` / `coral` | `#FFC857` / `#F87171` | Acentos para usar **solo sobre marino** |

## Contraste verificado

| Elemento | Colores | Contraste | Mínimo | |
| :--- | :--- | :--- | :--- | :--- |
| Texto principal | `#002B4D` sobre `#DCE7F0` | 11.5:1 | 4.5:1 | ✅ |
| Texto principal | `#002B4D` sobre `#FFFFFF` | 14.5:1 | 4.5:1 | ✅ |
| Texto secundario | `#4A6579` sobre `#DCE7F0` | 4.9:1 | 4.5:1 | ✅ |
| Texto secundario | `#4A6579` sobre `#FFFFFF` | 6.1:1 | 4.5:1 | ✅ |
| Botón primario (texto sobre celeste) | `#002B4D` sobre `#8ACAFF` | 8.2:1 | 4.5:1 | ✅ |
| Botón oscuro / SOS (texto blanco) | `#FFFFFF` sobre `#002B4D` | 14.5:1 | 4.5:1 | ✅ |
| Enlaces y acentos | `#176AA6` sobre `#DCE7F0` | 4.6:1 | 4.5:1 | ✅ |
| Enlaces y acentos | `#176AA6` sobre `#FFFFFF` | 5.8:1 | 4.5:1 | ✅ |
| Enlaces sobre fondo | `#0F5489` sobre `#DCE7F0` | 6.3:1 | 4.5:1 | ✅ |
| Error / peligro | `#C42B1C` sobre `#DCE7F0` | 4.5:1 | 4.5:1 | ✅ |
| Botón peligro (texto blanco) | `#FFFFFF` sobre `#C42B1C` | 5.7:1 | 4.5:1 | ✅ |
| Advertencia | `#A5470A` sobre `#DCE7F0` | 4.8:1 | 4.5:1 | ✅ |
| Éxito | `#0B6B33` sobre `#DCE7F0` | 5.3:1 | 4.5:1 | ✅ |
| Borde de campos de texto | `#5F7B91` sobre `#FFFFFF` | 4.4:1 | 3:1 | ✅ |
| Borde de campos sobre el fondo | `#5F7B91` sobre `#DCE7F0` | 3.5:1 | 3:1 | ✅ |
| Acento sobre marino | `#8ACAFF` sobre `#002B4D` | 8.2:1 | 4.5:1 | ✅ |
| Dorado sobre marino | `#FFC857` sobre `#002B4D` | 9.4:1 | 4.5:1 | ✅ |
| Coral sobre marino | `#F87171` sobre `#002B4D` | 5.2:1 | 4.5:1 | ✅ |

Valores calculados con la fórmula de luminancia relativa de WCAG 2.x a partir de las constantes reales de `palette.dart`.

## Estándares aplicados

- **Contraste (WCAG 1.4.3 / 1.4.11):** texto >= 4.5:1 y bordes de componentes >= 3:1.
- **No depender solo del color (1.4.1):** los estados de gravedad y errores llevan icono y texto.
- **Zonas táctiles (2.5.8 / Material):** mínimo 48x48 dp en botones, iconos y enlaces (`materialTapTargetSize.padded`).
- **Foco visible (2.4.7):** borde de 2.2 px en campos y `focusColor` del tema.
- **Texto escalable:** la app respeta el tamaño de fuente del sistema y ofrece escala 90%-130% y modo de alto contraste.
- **Movimiento:** las animaciones son cortas (110-600 ms) y de carácter funcional.
- **Material 3:** `ColorScheme` completo, componentes tematizados (botones, campos, navegación, diálogos, hojas, snackbars, switches, checkbox) y una escala de espaciado de 4 dp (`Espacio`) y radios (`Radios`).

## Botones (`BotonPrincipal`)

| Variante | Aspecto | Uso |
| :--- | :--- | :--- |
| Primario (por defecto) | Celeste con texto marino | Acción principal (como "Iniciar sesión" del mockup) |
| `secundario: true` | Blanco con borde marino | Acción alternativa (como "Crear cuenta") |
| `oscuro: true` | Marino con texto blanco | Acciones sobre fondos claros que requieren énfasis |
| `peligro: true` | Rojo con texto blanco | Acciones destructivas o de emergencia |
