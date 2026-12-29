# inscrip

Inscripciones de la nueva gestión escolar del colegio JOHN ANDREWS.
Usa el mismo proyecto Supabase (tablas, usuarios e identificadores) que la
app `control`.

```powershell
flutter pub get
flutter run -d windows
flutter analyze
flutter test
```

- Configuración: copiar `.env.example` a `.env` (credenciales de `control`).
- Base de datos: `supabase/migrations/*.sql` (ejecutar a mano, en orden).
- Decisiones pendientes: [docs/CONSIDERACIONES.md](docs/CONSIDERACIONES.md).
