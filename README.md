# Task Manager — API REST com Node.js + MySQL

## Estrutura dos arquivos

```
backend/
  server.js        ← API Express
  database.sql     ← Script para criar o banco
  package.json     ← Dependências Node
  .env             ← Configurações (editar antes de rodar)

flutter_changes/
  api_service.dart    ← Substitui database_helper.dart
  task_provider.dart  ← Substitui o task_provider.dart original
```

---

## 1. Configurar o MySQL

Abra o MySQL e execute:

```bash
mysql -u root -p < backend/database.sql
```

Ou cole o conteúdo de `database.sql` direto no MySQL Workbench.

---

## 2. Configurar e rodar o backend

```bash
cd backend

# Instalar dependências
npm install

# Editar o .env com sua senha do MySQL
# DB_PASSWORD=sua_senha_aqui

# Rodar o servidor
npm start
```

Você verá:
```
✅ MySQL conectado com sucesso!
🚀 API rodando em http://localhost:3000
```

Teste no navegador: http://localhost:3000/tasks

---

## 3. Atualizar o projeto Flutter

### 3a. Adicionar o pacote http

No `pubspec.yaml`, remova `sqflite` e `path`, e adicione `http`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  http: ^1.1.0          # ← adicionar
  intl: ^0.18.1
  flutter_slidable: ^3.0.0
  # sqflite: ^2.3.0     ← remover
  # path: ^1.8.3        ← remover
```

Depois rode:
```bash
flutter pub get
```

### 3b. Substituir os arquivos

- `lib/database/database_helper.dart` → pode **deletar** (não é mais usado)
- `lib/database/task_provider.dart` → substituir pelo `flutter_changes/task_provider.dart`
- Copiar `flutter_changes/api_service.dart` para `lib/database/api_service.dart`

### 3c. Permissão de rede no Android

Em `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Dentro de <manifest> -->
<uses-permission android:name="android.permission.INTERNET" />

<!-- Dentro de <application> -->
android:usesCleartextTraffic="true"
```

### 3d. URL da API no api_service.dart

| Onde está rodando          | URL                              |
|---------------------------|----------------------------------|
| Emulador Android           | `http://10.0.2.2:3000`           |
| Dispositivo físico (Wi-Fi) | `http://192.168.X.X:3000`        |
| iOS Simulator              | `http://localhost:3000`          |

---

## Endpoints da API

| Método  | Rota                | Descrição                        |
|---------|---------------------|----------------------------------|
| GET     | /tasks              | Lista todas as tarefas           |
| GET     | /tasks?status=0     | Filtra por status                |
| GET     | /tasks?prioridade=2 | Filtra por prioridade            |
| GET     | /tasks?search=texto | Pesquisa por título/descrição    |
| GET     | /tasks/stats        | Estatísticas                     |
| POST    | /tasks              | Cria nova tarefa                 |
| PUT     | /tasks/:id          | Atualiza tarefa completa         |
| PATCH   | /tasks/:id/status   | Atualiza só o status             |
| DELETE  | /tasks/:id          | Exclui uma tarefa                |
| DELETE  | /tasks              | Exclui todas as concluídas       |
