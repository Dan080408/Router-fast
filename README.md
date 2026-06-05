# Router Fast

## Descripción del Proyecto

Router Fast es una aplicación móvil desarrollada en Flutter y Dart que permite calcular distancias y tiempos estimados de traslado mediante un sistema híbrido de navegación.

Su principal característica es contar con dos modos de funcionamiento:

* **Modo Offline:** Permite calcular rutas y tiempos sin necesidad de conexión a internet mediante un algoritmo local basado en el análisis contextual de direcciones y la fórmula matemática de Haversine.
* **Modo Online:** Permite utilizar mapas interactivos, visualizar calles reales y consultar información de navegación en tiempo real cuando existe conexión a internet.

## La aplicación fue creada como una alternativa ligera a los sistemas de navegación tradicionales, evitando la descarga de mapas pesados y ofreciendo una solución rápida para situaciones donde el usuario pierde la conexión a internet o se encuentra en zonas con señal limitada.

## Características Principales

* Inicio de sesión y registro de usuarios.
* Cálculo de rutas en modo offline.
* Estimación de distancia y tiempo de llegada.
* Cálculo para diferentes medios de transporte:

  * Caminando
  * Bicicleta
  * Automóvil
* Navegación mediante mapas en tiempo real (modo online).
* Historial de rutas consultadas.
* Eliminación individual o total del historial.
* Cambio entre modo claro y modo oscuro.
* Detección automática del estado de la conexión.
* Interfaz sencilla, ligera y fácil de utilizar.

---

## Tecnologías Utilizadas

* Flutter
* Dart
* GPS del dispositivo
* Algoritmo de cálculo mediante fórmula de Haversine
* Almacenamiento local para historial de rutas

---

## Instalación

### Requisitos

* Android 8.0 o superior.
* Permisos de ubicación habilitados.
* Conexión a internet para el primer inicio de sesión y sincronización inicial.

### Pasos de instalación

1. Descargar el archivo APK de Router Fast.
2. Instalar la aplicación en el dispositivo Android.
3. Conceder los permisos de ubicación cuando la aplicación lo solicite.
4. Crear una cuenta o iniciar sesión.
5. Realizar la sincronización inicial con internet.
6. Una vez completado el registro, la aplicación podrá utilizarse tanto en modo online como en modo offline.

---

## Uso de la Aplicación

### Modo Offline

1. Iniciar sesión.
2. Abrir la pestaña **Offline**.
3. Verificar la ubicación actual obtenida mediante GPS.
4. Ingresar los datos del destino:

   * País
   * Ciudad
   * Municipio
   * Colonia
   * Calle
   * Número exterior
5. Presionar **Calcular Ruta**.
6. Consultar la distancia estimada y los tiempos de traslado.
7. Utilizar el botón **Nueva Ruta** para realizar otra consulta.

### Modo Online

1. Acceder a la pestaña **Online**.
2. Verificar que exista conexión a internet.
3. Seleccionar un destino directamente en el mapa.
4. Consultar la ruta generada y los tiempos estimados de llegada.

### Historial

1. Abrir la pestaña **Historial**.
2. Consultar rutas previamente guardadas.
3. Eliminar rutas individuales o limpiar el historial completo.

### Configuración

Desde la pestaña **Ajustes** es posible:

* Consultar la información del perfil.
* Cerrar sesión.
* Cambiar entre modo claro y oscuro.
* Verificar el estado actual de la conexión.

---

## Autores

* Cristian Daniel González Santiago
* Wendy Fabiola Pérez Hernández

Proyecto desarrollado para la asignatura de Programación en CETis 131.
