# Super Repartidor

Aplicación Flutter para que el repartidor inicie sesión, consulte sus pedidos
asignados, vea la dirección y coordenadas de entrega en un mapa y marque un
pedido como entregado.

## Arquitectura

- `features/auth`: inicio/cierre de sesión con Firebase Authentication.
- `features/delivery/domain`: entidades, contratos y casos de uso.
- `features/delivery/data`: lecturas y actualizaciones directas de Firestore.
- `features/delivery/presentation`: listado, detalle, mapa y estado de UI.

La app escucha `pedidos` en tiempo real, filtrando `repartidor_id` por el UID
autenticado. Al asignar o quitar un pedido, la lista refleja el cambio sin
recargar. Al confirmar la entrega, una transacción solo actualiza
`pedidos/{id}.estado` a `entregado`.

El mapa usa OpenStreetMap y las coordenadas `latitud`/`longitud` de la dirección.
No requiere una API key de mapas ni rastrea la ubicación del repartidor.

## Firebase y permisos

La regla activa permite al repartidor leer solo los pedidos asignados a su UID
y actualizar únicamente `estado` a `entregado`. No permite leer `direcciones`;
la app necesita además una fuente autorizada para la dirección de entrega.

El backend callable de `functions/` contiene la lógica para devolver la
dirección del pedido asignado y cambiar únicamente su estado a `entregado` sin
modificar las reglas. Sigue siendo código local, no desplegado; Cloud Functions
requiere el plan Blaze. Sin un backend desplegado o una autorización para
ampliar las reglas, el cliente no puede leer ni actualizar pedidos de
repartidor.

## Configuración local

La app Android de `com.example.superrepartidor_app` ya está registrada en el
proyecto `supereconomico-99082`. FlutterFire generó
`lib/firebase_options.dart` y `android/app/google-services.json` para Android y
Web. Ejecuta normalmente con `flutter run`.

No agregues claves de service account al cliente. Para usar emuladores locales,
agrega `--dart-define=USE_FIREBASE_EMULATORS=true`. En Android Emulator la app
usa `10.0.2.2`; para un dispositivo físico configura
`FIREBASE_EMULATOR_HOST` con la IP del equipo que ejecuta los emuladores.

## Funciones backend

El código callable está en `functions/`. Desplegar Cloud Functions en Firebase
requiere Blaze. El archivo `firebase.json` configura los emuladores locales.

```powershell
cd functions
npm test
```

Después de configurar Firebase y los emuladores:

```powershell
firebase emulators:start --only auth,firestore,functions
```
