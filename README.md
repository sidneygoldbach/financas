# Sistema Financeiro - Delphi

Sistema de gestão financeira desenvolvido em Delphi FireMonkey com integração à API do Asaas.

## 📋 Funcionalidades

- **Dashboard**: Visão geral das métricas financeiras
- **Gestão de Clientes**: Cadastro e gerenciamento de clientes/inquilinos
- **Módulo Financeiro**: Controle de receitas e despesas
- **Cobranças**: Geração e acompanhamento de cobranças
- **Integração Asaas**: API completa para pagamentos

## 🛠️ Tecnologias

- **Delphi**: FireMonkey (FMX) para interface multiplataforma
- **API**: Integração com Asaas para pagamentos
- **Banco de Dados**: SQLite/FireDAC
- **Arquitetura**: MVC com DataModule

## 📁 Estrutura do Projeto

```
FINANCAS/
├── Forms/              # Formulários da aplicação
│   ├── uPrincipal.pas  # Formulário principal
│   ├── uDashboard.pas  # Dashboard
│   ├── uClientes.pas   # Gestão de clientes
│   ├── uFinanceiro.pas # Módulo financeiro
│   └── uCobrancas.pas  # Cobranças
├── Units/              # Units auxiliares
│   ├── uDataModule.pas # DataModule principal
│   ├── uAsaasAPI.pas   # Integração com API Asaas
│   └── uUtils.pas      # Utilitários
└── Resources/          # Recursos (ícones, imagens)
```

## 🚀 Como Executar

1. Abra o projeto `SistemaFinancas.dproj` no Delphi
2. Configure as dependências do FireMonkey
3. Compile e execute o projeto
4. Configure a API do Asaas nas configurações

## 📝 Configuração

- Configure sua chave da API do Asaas
- Ajuste as configurações de banco de dados
- Personalize os parâmetros do sistema

## 🔧 Requisitos

- Delphi 10.3 ou superior
- FireMonkey (FMX)
- Conexão com internet para API Asaas

## 📄 Licença

Este projeto é proprietário e confidencial.