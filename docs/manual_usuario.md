# Manual de Usuario — Wallet UNSAAC

**Versión de la aplicación:** `10.0.0`  
**Público objetivo:** Estudiantes de la Universidad Nacional de San Antonio Abad del Cusco (UNSAAC).

## 1. Inicio de Sesión y Registro
1. Al abrir **Wallet UNSAAC**, el sistema verifica si existe una sesión activa.
2. Si no has iniciado sesión, ingresa tu correo electrónico y contraseña y pulsa **«Iniciar sesión»**.
3. Si eres usuario nuevo, pulsa **«Crear cuenta»**, completa tu nombre, correo y contraseña (mínimo 6 caracteres) y confirma.
4. En caso de olvidar tu clave, selecciona **«¿Olvidaste tu contraseña?»** para recibir el enlace de restablecimiento.

## 2. Pantalla Principal: Billetera (`/home`)
- **Tarjeta de Saldo Disponible:** Muestra tu saldo neto, total de ingresos y total de egresos en soles (`S/`). Puedes tocar el ícono de ojo para activar el **modo privacidad** y ocultar los importes en lugares públicos.
- **Tarjeta de Clima en Cusco:** Pulsa **«Consultar clima»** para obtener la temperatura y viento actual desde Open-Meteo. Si no hay conexión, se muestra un aviso claro con el botón **«Reintentar»** (y, si existe una lectura previa, el dato en caché marcado como *«Desactualizado»*), sin afectar tus movimientos.
- **Registrar Ingreso / Egreso:** Usa los botones rápidos **«+ Ingreso»** o **«− Egreso»**, escribe el concepto y el monto mayor a cero.
- **Buscar, Filtrar, Editar y Eliminar:**
  - Filtra por **Todos**, **Ingresos** o **Egresos** y busca por concepto o categoría en tiempo real.
  - Toca un movimiento para ver su detalle completo (`/movement/:id`), el ícono de lápiz para editarlo o el ícono de papelera para eliminarlo (con opción **«Deshacer»** en la notificación inferior).
- **Personalización Visual:** Desde la barra superior puedes alternar entre tema **Claro / Oscuro / Sistema** y cambiar el **color semilla Material 3** (Guinda UNSAAC, Azul, Esmeralda, etc.).

## 3. Panel Financiero (`/dashboard`)
1. Selecciona la pestaña central **«Panel»** en la barra inferior.
2. Revisa tus indicadores clave (KPIs): **Saldo neto**, **Movimientos**, **Ingresos**, **Egresos** y la **comparación porcentual de gastos** frente al mes anterior.
3. Combina filtros por tipo (*Todos / Ingresos / Egresos*) y período (*Todo / 7 días / 30 días / Este mes*).
4. Explora las tres visualizaciones interactivas:
   - **Distribución por categoría** (gráfica circular con porcentajes y leyenda).
   - **Ingresos vs. egresos por mes** (gráfica de barras comparativa).
   - **Evolución del saldo acumulado** (gráfica lineal cronológica).
5. Toca el botón de descarga (**Exportar CSV**) para copiar al portapapeles el resumen agregado por categoría sin incluir datos personales.

## 4. Perfil y Cierre de Sesión (`/profile`)
Desde la pestaña **«Perfil»** puedes visualizar tu nombre, correo, identificador de usuario (`UID`), actualizar tu nombre visible y cerrar sesión de forma segura.

## 5. Preguntas Frecuentes
- **¿Qué pasa si me quedo sin Internet?** Puedes seguir consultando tus movimientos almacenados en la caché local de Cloud Firestore; al recuperar conectividad, los cambios se sincronizan automáticamente.
- **¿Por qué el saldo del Panel difiere del de Billetera?** Verifica si dejaste activo un filtro de tipo (*solo Egresos*) o de período (*7 días*, *Este mes*) en el Panel.
