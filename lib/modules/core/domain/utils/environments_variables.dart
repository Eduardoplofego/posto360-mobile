/// Endereco e chave publica (anon) do Supabase.
///
/// Os valores padrao valem quando o build nao recebe `--dart-define`, que e o
/// caso do `flutter build appbundle --release` do docs/RELEASE.md. Sem eles o
/// cliente do Supabase fica sem endereco e nenhum envio direto ao Storage sai
/// do aparelho (PDF dos chamados, foto do checklist). A chave anon e publica:
/// vai dentro de todo app que fala com o Supabase.
class EnvironmentsVariables {
  static String get supaseBackendUrl => const String.fromEnvironment(
    'SUPABASE_BACKEND_URL',
    defaultValue: 'https://glvskgxbkdmgrzrvsscw.supabase.co',
  );
  static String get anonKEY => const String.fromEnvironment(
    'ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdsdnNrZ3hia2RtZ3J6cnZzc2N3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3MTI5Mjk2NDcsImV4cCI6MjAyODUwNTY0N30.Disfcnf-mJ1q4hqUP11HMRUVw71uU0MX0bcCQu7kPQc',
  );
}
