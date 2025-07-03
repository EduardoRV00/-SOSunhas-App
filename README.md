# SOSunhas

Sistema de apoio e acolhimento para mulheres em situação de risco, com interface de agendamento disfarçada, botão de pânico inteligente, chat com IA e integrações robustas de automação, IA e dados em tempo real.

---

## 🗂️ Menu

- [Visão Geral](#visão-geral)
- [Diagrama de Fluxo do Sistema](#diagrama-de-fluxo-do-sistema)
- [Arquitetura do App](#arquitetura-do-app)
- [Gerenciamento de Estado, Rotas e DI](#gerenciamento-de-estado-rotas-e-di)
- [Principais Funcionalidades](#principais-funcionalidades)
- [Arquitetura da IA e Infraestrutura](#arquitetura-da-ia-e-infraestrutura)
- [Imagens do App e Prints do Sistema](#imagens-do-app-e-prints-do-sistema)
- [Futuras Expansões](#futuras-expansões-e-escalabilidade)
- [Como Rodar o Projeto](#como-rodar-o-projeto)

---

## Visão Geral

**SOSunhas** é um app mobile (Flutter) que permite a mulheres em situação de risco pedir ajuda de maneira rápida e discreta.  
O projeto oferece uma experiência segura com um botão de pânico que grava áudio, coleta localização, aciona contatos de emergência e integra toda a comunicação com uma IA que pode conversar, acolher, orientar e acionar alertas em casos graves.

---

## Diagrama de Fluxo do Sistema

```mermaid
flowchart TD
    AppFlutter((App Flutter))
    n8n[n8n Orquestrador]
    IA[IA GPT-4 mini]
    WhatsApp[WhatsApp Evolution API]
    Redis[Redis]
    Postgres[PostgreSQL]
    Webhooks(Webhooks HTTP)
    Contato[Contato de Emergência]
    Notificacoes[Notificações no App]

    AppFlutter -- Mensagem/cadastro/botão pânico --> n8n
    n8n -- Mensagem --> IA
    IA -- Resposta/Análise --> n8n
    n8n -- Atualiza histórico --> Postgres
    n8n -- Buffer --> Redis
    n8n -- Dispara webhook --> Contato
    n8n -- Envia msg --> WhatsApp
    n8n -- Retorna resposta --> AppFlutter
    AppFlutter -- Notifica --> Notificacoes
```

## Arquitetura do App

- Flutter 3.x – App multi-plataforma, modularizado por features.

- Firebase Auth & Firestore – Autenticação, perfil, localização dos registros e chat/registro de chamados.

- n8n – Orquestrador de automações, integra WhatsApp, IA, banco e webhooks.

- PostgreSQL – Banco principal dos cadastros, históricos e logs.

- Redis – Buffer de mensagens e controle temporário de estado.

- Docker – Todos os serviços rodam isolados, prontos para escalabilidade.

- Evolution API – Integração com WhatsApp para alertas e acolhimento.

## Gerenciamento de Estado, Rotas e DI

- **Gerenciamento de estado:**
*flutter_bloc para autenticação, chat, cadastro, histórico e lógica de UI.*

- **Rotas:**
*go_router com navegação declarativa, rotas protegidas por autenticação, navegação modular.*

- **Injeção de Dependências:**
*get_it + injectable para prover serviços, repositórios e cubits de forma desacoplada.*

- **Pastas principais:**

```
lib/
  core/
    di/                 # Injeção de dependência
    theme.dart          # Temas
  features/
    auth/               # Login, cadastro, redefinição
    emergency/          # Botão de pânico e histórico
    chat/               # Chat com IA
    notifications/      # Notificações recebidas
    profile/            # Perfil da usuária
```

## Principais Funcionalidades
- **Login seguro ** 
  (email/senha, cadastro validado, redefinição de senha)

- **Cadastro detalhado**
  (Nome, foto de perfil, data de nascimento, CPF, cidade/região administrativa, endereço, palavras-chave de emergência e contato de emergência.)

- **Home com app bar personalizada**
  (Saudação, estado da usuária, ícones de perfil e notificações.)

- Botão de Pânico

    - Grava áudio na hora

    - Salva localização e timestamp

    - Exibe animação de “gravando...”

    - Dispara alerta (webhook) ao contato de emergência cadastrado

    - Salva registro no Firestore

- Chat seguro com IA (GPT-4 mini via n8n)

    - Fluxo todo orquestrado no n8n (envio/recebimento, contexto por UUID, respostas personalizadas)

    - Histórico local e no backend

- Histórico de Chamados

    - Lista todas as ativações do botão de pânico, coordenadas e telefone de emergência

- Tela de Contatos de Apoio

    - Informações de núcleos jurídicos e Defensoria Pública, com telefone, endereço, email e horários

- Integração com WhatsApp

    - Alertas automáticos e interações via Evolution API

- Notificações internas

    - Visualização das mensagens do sistema, via push ou nativas

## Arquitetura da IA e Infraestrutura

**Detalhes técnicos conforme desenvolvido:**

- Infraestrutura
    - VPS Hetzner (Cloud) com Docker, Portainer para gerenciar containers do n8n, Redis, PostgreSQL, Evolution API e IA.
- n8n (Self-hosted)
    - Orquestra cadastro, chat, alertas e integra todos os sistemas via Webhooks.
    - Fluxo: Recebe mensagem > IA classifica perfil de risco > Orienta usuária ou dispara alerta.
- Redis
    - Buffer intermediário de mensagens e controle de estado.
- PostgreSQL
    - Registra dados cadastrais, históricos de interação, alertas.
- WhatsApp Evolution API
    - Comunicação rápida e “humana”, disparo de alertas e resposta automatizada em situações críticas.


## Imagens do App e Prints do Sistema

📱 **Exemplos de telas do app**
![Tela de login](assets/images/imagem5.png)
![Tela de cadastro](assets/images/imagem6.png)
![Tela do botão de emergência](assets/images/imagem7.png)
![Tela de chat](assets/images/imagem8.png)
![Tela de historico](assets/images/imagem9.png)
![Tela de perfil](assets/images/imagem10.png)

🖥️ **Prints dos serviços**
![Dashboard VPS Hetzner](assets/images/imagem1.png)
![Containers no Portainer](assets/images/imagem2.png)
![Fluxo do n8n](assets/images/imagem3.png)
![Banco de dados no pgAdmin](assets/images/imagem4.png)

---

## 📈 Futuras Expansões e Escalabilidade

Este projeto foi desenvolvido com arquitetura modular e escalável, permitindo diversas evoluções estratégicas à medida que a base de usuárias cresce e novas necessidades surgem.

Entre os aprimoramentos previstos, destacamos:

- **📊 Dashboard Administrativo em Tempo Real**  
  Um painel central poderá ser implementado para que a equipe responsável acompanhe:
  - Chamados emergenciais
  - Alertas gerados pela IA
  - Classificações de risco por perfil
  - Engajamento com orientações e conteúdos educativos

  Esse painel poderá ser desenvolvido com ferramentas como Superset, Metabase, Retool ou front-end próprio.

- **👩‍💻 Atendimento e Suporte Humanizado**  
  A equipe técnica, psicológica ou jurídica poderá:
  - Atender diretamente pelo WhatsApp (via API Evolution)
  - Responder alertas disparados pela IA
  - Analisar histórico de mensagens e evolução dos atendimentos
  - Acompanhar métricas para decisões rápidas e baseadas em dados

- **🗺️ Mapeamento Territorial com GeoJSON**  
  A plataforma poderá incorporar camadas geográficas usando arquivos `GeoJSON`, possibilitando:
  - Visualização de microáreas com maior incidência de risco
  - Cruzamento de dados sociodemográficos com alertas do sistema
  - Identificação de territórios vulneráveis com maior precisão

- **📍 Rastreamento com Geolocalização em Tempo Real**  
  Com consentimento da usuária, será possível ativar um **modo de segurança com rastreamento GPS contínuo**, permitindo:
  - Acompanhamento da rota planejada por ela
  - Detecção de desvios inesperados ou mudanças bruscas de direção
  - Análise da **velocidade de deslocamento** (por exemplo: se a mulher for raptada e colocada em um carro, um aumento repentino de velocidade pode indicar perigo)
  - Emissão automática de alertas para contatos de emergência em caso de comportamento anômalo

- **📡 Inteligência Preditiva e Prevenção Automatizada**  
  Cruzando localização, comportamento e perfis de risco, a IA poderá:
  - Antecipar situações de vulnerabilidade
  - Disparar recomendações preventivas
  - Oferecer suporte mais proativo e adaptado ao contexto de cada mulher

---

*Essas funcionalidades fazem parte do roadmap do projeto e poderão ser incorporadas sem comprometer a estrutura atual, graças à arquitetura baseada em containers Docker, mensagens com Redis, fluxos de automação no n8n e integrações API-first com PostgreSQL e Evolution API.*

---

## Como Rodar o Projeto

### 1. Requisitos:

- Flutter 3.29.3 instalado

- Acesso ao Firebase (Auth, Firestore) - No caso desse projeto o firebase já está configurado

- Acesso ao backend n8n/Postgres/Redis (endereços de webhook configurados) - No caso desse projeto, essas configurações já estão prontas e disponível para avalição

### 2. Clone o repositório:

```
git clone https://github.com/sua-conta/sosunhas.git
cd sosunhas

```

### 3. Configure o Firebase (Não precisa, mas seria da seguinte forma):

- Adicione google-services.json (Android) e GoogleService-Info.plist (iOS)

- Habilite Auth, Firestore e Storage

### 4. Instale dependências

```
flutter pub get

``` 

### 4. Execute

```
flutter run

``` 

## Diferenciais

- Arquitetura limpa, modular e pronta para escalar

- Experiência centrada na usuária, com atenção à privacidade e segurança

- IA ativa, automatizada e personalizável via fluxos n8n

- Integração full-stack com backend customizado, automações e alertas

- Pronto para evoluir: Dashboard, GeoJSON, IA preditiva e muito mais

## Autores do projeto:

- Eduardo Rocha Vargas (DEV and Business and UI/UX)
- Josane (Business)
- Danielle de Paula (UI/UX)
- Gabriel Trois (Dev IA/chatbot and Business)
- Shaka Nken (Marketing)

---

*Projeto desenvolvido no Hackathon Campus Party BR 2024 – Desafio Mulher Mais Segura.*

---