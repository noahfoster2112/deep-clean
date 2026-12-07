# Deep Clean

A PowerShell storage audit and diagnostic tool for Windows. This release is based on the recovered Deep Clean V6 Audit script.

## O que a auditoria mostra

- Espaço disponível nas unidades do sistema de arquivos.
- Tamanho das subpastas de cada área examinada, em GiB. O limite padrão é 0,5 GiB.
- Programas registrados no Windows e a estimativa de tamanho informada por seus instaladores.

O único arquivo que o script grava é o relatório, quando solicitado com `-OutputPath`. Escolha um nome novo. A auditoria pode demorar em diretórios grandes, e os totais incluem apenas os arquivos que a conta consegue ler.

## Como executar

Requer Windows e PowerShell 5.1 ou posterior. No PowerShell, abra a pasta do projeto e execute:

```powershell
.\Invoke-DeepCleanAudit.ps1
```

Para limitar a varredura e salvar o resultado:

```powershell
.\Invoke-DeepCleanAudit.ps1 -Root "$env:USERPROFILE\Downloads" -OutputPath .\deep-clean-audit.txt
```

O relatório pode conter o nome do computador, caminhos de usuário e a lista de programas instalados. Revise esses dados antes de compartilhar o arquivo.
