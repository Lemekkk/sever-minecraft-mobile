# 📱 Termux Minecraft Server (Auto-RAM & Modo Roteador)

Script automatizado em Bash para criar e gerenciar um servidor de Minecraft (**PaperMC**) no Android via **Termux**, com detecção automática de memória RAM (proteção contra crash do sistema) e configuração pronta para abertura de portas no roteador (*Port Forwarding*), sem depender de túneis externos.

---

## 🚀 Recursos Principais
- **Auto-RAM Anti-Crash:** Lê a memória física do celular (`/proc/meminfo`) e aplica o teto seguro automaticamente (ex: `4096M` em aparelhos de 8 GB) para evitar que o Android encerre o Termux.
- **Dependências Automáticas:** Instala **OpenJDK 21**, `git`, `curl`, `jq`, `iproute2` e `termux-api`.
- **PaperMC Atualizado:** Baixa diretamente a build estável mais recente da API oficial do PaperMC.
- **Diagnóstico de Rede:** Exibe o **IP Local** (para configurar no roteador) e o **IP Público** (para enviar aos amigos) a cada inicialização.
- **Segundo Plano Ativo:** Usa `termux-wake-lock` para impedir a suspensão do servidor com a tela bloqueada.

---

## 📥 Como Instalar no Termux (Clonando o Repositório)

> **Importante:** Utilize a versão oficial do Termux disponibilizada no **F-Droid** ou no **GitHub** (a versão da Google Play Store está desatualizada e apresenta falhas de repositório).

Abra o Termux, copie e cole os comandos abaixo no terminal:

### 1. Atualizar o Termux e instalar o Git
```bash
pkg update -y && pkg upgrade -y && pkg install git -y
