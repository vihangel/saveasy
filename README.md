# Save Easy

Aplicativo de boas ações e doações: pessoas e organizações publicam campanhas, doam e acompanham o impacto.

**Demo online:** https://vihangel.github.io/saveasy/

## Estado

Protótipo funcional em Flutter, baseado no Figma do produto. Roda com back-end Supabase (migrations versionadas em `supabase/`) ou em modo mock totalmente local, com dados persistidos no aparelho.

## Rodando

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run                              # back-end Supabase (padrão)
flutter run --dart-define=BACKEND=mock   # tudo local, sem internet
```

## Stack

Flutter · Dart · Supabase · shared_preferences
