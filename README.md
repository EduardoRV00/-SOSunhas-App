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
flutter_bloc para autenticação, chat, cadastro, histórico e lógica de UI.

- **Rotas:**
go_router com navegação declarativa, rotas protegidas por autenticação, navegação modular.

- **Injeção de Dependências:**
get_it + injectable para prover serviços, repositórios e cubits de forma desacoplada.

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