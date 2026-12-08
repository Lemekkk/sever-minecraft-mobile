# 📱 Termux Minecraft Server (Auto-RAM & Modo Roteador)

Script automatizado em Bash para criar, configurar e rodar um servidor de Minecraft (**PaperMC**) no Android via **Termux**, com detecção automática de memória RAM (proteção anti-crash) e conexão direta pela porta do roteador (*Port Forwarding*), sem depender de túneis externos.

## 📋 Pré-requisitos

1. **Termux oficial:** Instale pelo **F-Droid** ou **GitHub** (não use a versão da Play Store, pois está desatualizada e falha ao baixar pacotes).

2. **Acesso ao Roteador:** Para liberar a porta `25565` para jogadores externos.

## 🚀 Passo a Passo: Clonar e Instalar no Termux

Abra o Termux e execute os blocos de comandos abaixo na ordem:

### 1. Atualizar o Termux e instalar o Git

```
pkg update -y && pkg upgrade -y && pkg install git -y

```

### 2. Clonar o repositório do GitHub

```
git clone https://github.com/Lemekkk/sever-minecraft-mobile.git

```

### 3. Entrar na pasta e rodar o instalador automático

```
cd sever-minecraft-mobile
chmod +x install.sh
./install.sh

```

> Durante a instalação, o script detecta a RAM do seu celular e sugere o valor seguro automaticamente (basta pressionar **ENTER** para confirmar).

## ▶️ Todos os Comandos para Rodar e Gerenciar o Servidor

Depois de instalado, o servidor fica salvo na pasta `~/mc-server`. Use os comandos abaixo no dia a dia:

### Iniciar o servidor

```
cd ~/mc-server && ./start.sh

```

### Parar o servidor com segurança (sem corromper o mapa)

Digite diretamente no console do Termux enquanto o servidor estiver rodando:

```
stop

```

*(Nunca feche o aplicativo direto sem antes usar `stop` e aguardar o processo encerrar).*

### Comandos úteis dentro do console do servidor

```
op SeuNick                  # Dá permissão de administrador (OP) para um jogador
whitelist on                # Ativa a lista de jogadores permitidos
whitelist add NickDoAmigo   # Libera a entrada de um amigo específico
save-all                    # Força o salvamento imediato do mundo
list                        # Mostra quem está online no momento

```

### Editar configurações do mundo (`server.properties`)

Para mudar modo de jogo, dificuldade, limite de jogadores ou permitir Minecraft pirata (`online-mode=false`):

```
nano ~/mc-server/server.properties

```

*(Para salvar no editor `nano`: pressione **CTRL + O**, depois **ENTER**, e **CTRL + X** para sair).*

### Adicionar Plugins (Pasta `plugins`)

Caso baixe algum plugin (`.jar`) na pasta Downloads do celular, mova-o para o servidor com:

```
termux-setup-storage
cp ~/storage/downloads/nome-do-plugin.jar ~/mc-server/plugins/

```

*(Reinicie o servidor após adicionar novos plugins).*

### Fazer Backup do Mundo

Cria uma cópia compactada da pasta do mundo com a data atual:

```
cd ~/mc-server && tar -czvf backup-mundo-$(date +%F).tar.gz world world_nether world_the_end

```

### Atualizar o script do repositório (Git Pull)

Caso novas melhorias sejam enviadas para este repositório no GitHub:

```
cd ~/sever-minecraft-mobile && git pull && chmod +x install.sh

```

## 🧠 Divisão Segura de Memória RAM (Anti-Crash)

O `install.sh` lê a memória física do aparelho e bloqueia valores acima do teto seguro para evitar que o Android encerre o Termux por falta de memória:

| RAM Física do Celular | Reserva Android + JVM | Alocação Segura (`-Xmx`) | Teto Máximo Permitido | 
| ----- | ----- | ----- | ----- | 
| **4 GB** | \~2,5 GB | **1,5 GB (`1536M`)** | 2,0 GB (`2048M`) | 
| **6 GB** | \~3,0 GB | **3,0 GB (`3072M`)** | 3,5 GB (`3584M`) | 
| **8 GB** | \~4,0 GB | **4,0 GB (`4096M`)** | 4,5 GB (`4608M`) | 
| **12 GB ou mais** | \~6,0 GB | **6,0 GB (`6144M`)** | 8,0 GB (`8192M`) | 

## 🌐 Configuração do Roteador (Port Forwarding)

1. **Fixar o IP Local do Celular (Reserva de DHCP):**

   * Ao rodar `./start.sh`, anote o **IP Local** exibido (ex: `192.168.1.50`).

   * No painel do seu roteador (`192.168.0.1` ou `192.168.1.1`), acesse **Rede Local (LAN) > Reserva de DHCP** e vincule o endereço MAC do celular a esse IP.

2. **Abrir a Porta 25565:**

   * Acesse **Redirecionamento de Portas / Port Forwarding / Servidor Virtual**.

   * Crie a regra: **Porta Externa:** `25565` | **Porta Interna:** `25565` | **Protocolo:** `TCP/UDP` | **IP Destino:** o IP local fixado do celular.

3. **Evitar suspensão no Android 12+:**

   * Em **Configurações > Bateria > Termux**, marque **Sem restrições**.

   * Na tela de aplicativos recentes, toque no ícone do Termux e ative o **cadeado (Bloquear app)**.
