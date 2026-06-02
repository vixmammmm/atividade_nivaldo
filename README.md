Task Manager — Flutter com Hive
Aplicativo de gerenciamento de tarefas desenvolvido com Flutter, utilizando Hive como banco de dados local. Funciona na web, mobile e desktop.

Tecnologias utilizadas

Flutter — framework de desenvolvimento mobile/web/desktop
Hive — banco de dados local NoSQL (funciona na web via IndexedDB)
Provider — gerenciamento de estado
flutter_slidable — gestos de swipe nas tarefas
intl — formatação de datas


Estrutura do projeto
lib/
  database/
    database_helper.dart   ← CRUD com Hive
    task_provider.dart     ← Gerenciamento de estado
  models/
    task.dart              ← Modelo de dados
  screens/
    home_screen.dart       ← Tela principal
    task_detail_screen.dart← Detalhes da tarefa
    task_form_screen.dart  ← Criar/editar tarefa
  widgets/
    filter_chips.dart      ← Filtros de status/prioridade
    stats_card.dart        ← Card de estatísticas
  main.dart

Como rodar
1. Instalar dependências
bashflutter pub get
2. Rodar na web
bashflutter run -d chrome
3. Rodar no Windows
bashflutter run -d windows
4. Rodar no Android
bashflutter run -d android

Funcionalidades

Criar, editar e excluir tarefas
Filtrar por status (pendente, em andamento, concluída)
Filtrar por prioridade (baixa, média, alta)
Pesquisar tarefas por título, descrição ou categoria
Estatísticas gerais com barra de progresso
Dados persistidos localmente com Hive


Categorias disponíveis
Geral, Trabalho, Estudos, Desenvolvimento, Pessoal, Saúde, Finanças, Projetos

Prioridades e Status
PrioridadeÍconeAlta🔴Média🟡Baixa🟢
StatusDescriçãoPendenteAguardando inícioEm andamentoSendo executadaConcluídaFinalizada com sucesso
