# 📱 Termux Minecraft Bedrock Server (ARM64 Nativo & Auto-RAM)

Script automatizado em Bash para criar, configurar e rodar um servidor de **Minecraft Bedrock Edition** (Android, iOS, Windows 10/11 e Consoles) diretamente no celular via **Termux**.

Utiliza núcleo **PaperMC ARM64** combinado com **GeyserMC + Floodgate + ViaVersion**, garantindo suporte nativo à porta **19132 (UDP)**, autenticação via Xbox Live, pré-geração de mapa com **Chunky** e detecção automática de RAM (proteção anti-crash).

## 📋 Pré-requisitos

1. **Termux oficial:** Instale pelo **F-Droid** ou **GitHub** (não use a versão da Play Store, pois está desatualizada e falha ao baixar pacotes).
2. **Acesso ao Roteador:** Para liberar a porta **19132 (UDP)** para jogadores externos.

## 🚀 Passo a Passo: Clonar e Instalar no Termux

Abra o Termux e execute os blocos de comandos abaixo na ordem:

### 1. Atualizar o Termux e instalar o Git

```bash
pkg update -y && pkg upgrade -y && pkg install git -y
```

### 2. Clonar o repositório do GitHub

```bash
git clone https://github.com/Lemekkk/sever-minecraft-mobile.git
```

### 3. Entrar na pasta e rodar o instalador automático

```bash
cd sever-minecraft-mobile
chmod +x install.sh
./install.sh
```

> Durante a instalação, o script detecta a RAM do seu celular e sugere o valor seguro automaticamente (basta pressionar **ENTER** para confirmar).

## ▶️ Todos os Comandos para Rodar e Gerenciar o Servidor

Depois de instalado, o servidor fica salvo na pasta `~/mc-bedrock`. Use os comandos abaixo no dia a dia:

### Iniciar o servidor

```bash
cd ~/mc-bedrock && ./start.sh
```

### Parar o servidor com segurança (sem corromper o mapa)

Digite diretamente no console do Termux enquanto o servidor estiver rodando:

```text
stop
```

*(Nunca feche o aplicativo direto sem antes usar `stop` e aguardar o processo encerrar).*

### Comandos úteis dentro do console do servidor (Atenção ao prefixo `.`)

Por padrão, o **Floodgate** adiciona um ponto (`.`) antes do nome de jogadores do Minecraft Bedrock para diferenciá-los de contas Java. Sempre inclua o ponto ao dar OP ou adicionar na Whitelist:

```text
op .SeuNickXbox                  # Dá permissão de administrador (OP) para um jogador Bedrock
whitelist on                     # Ativa a lista de jogadores permitidos
whitelist add .NickDoAmigo       # Libera a entrada de um amigo específico
save-all                         # Força o salvamento imediato do mundo
list                             # Mostra quem está online no momento
```

*(Se o seu Gamertag da Xbox Live tiver espaços, coloque aspas: `op ".Seu Nick Xbox"`).*

### Editar configurações do mundo (`server.properties`)

Para mudar modo de jogo (`gamemode`), dificuldade (`difficulty`) ou limite de jogadores (`max-players`):

```bash
nano ~/mc-bedrock/server.properties
```

*(Para salvar no editor `nano`: pressione **CTRL + O**, depois **ENTER**, e **CTRL + X** para sair).*

### Adicionar Plugins (Pasta `plugins`)

Caso baixe algum plugin (`.jar`) compatível com Paper/Spigot na pasta Downloads do celular, mova-o para o servidor com:

```bash
termux-setup-storage
cp ~/storage/downloads/nome-do-plugin.jar ~/mc-bedrock/plugins/
```

*(Reinicie o servidor após adicionar novos plugins).*

### Fazer Backup do Mundo

Cria uma cópia compactada da pasta do mundo com a data atual:

```bash
cd ~/mc-bedrock && tar -czvf backup-bedrock-$(date +%F).tar.gz world world_nether world_the_end
```

### Atualizar o script do repositório (Git Pull)

Caso novas melhorias sejam enviadas para este repositório no GitHub:

```bash
cd ~/sever-minecraft-mobile && git pull && chmod +x install.sh
```

## 🧠 Divisão Segura de Memória RAM (Anti-Crash)

O `install.sh` lê a memória física do aparelho e bloqueia valores acima do teto seguro para evitar que o Android encerre o Termux por falta de memória:

| RAM Física do Celular | Reserva Android + JVM | Alocação Segura (`-Xmx`) | Teto Máximo Permitido |
| :--- | :--- | :--- | :--- |
| **4 GB** | ~2,5 GB | **1,5 GB (`1536M`)** | 2,0 GB (`2048M`) |
| **6 GB** | ~3,0 GB | **3,0 GB (`3072M`)** | 3,5 GB (`3584M`) |
| **8 GB** | ~4,0 GB | **4,0 GB (`4096M`)** | 4,5 GB (`4608M`) |
| **12 GB ou mais** | ~6,0 GB | **6,0 GB (`6144M`)** | 8,0 GB (`8192M`) |

## 🌐 Configuração do Roteador (Port Forwarding UDP 19132)

Diferente da edição Java (que usa TCP 25565), o **Minecraft Bedrock** utiliza exclusivamente o protocolo **UDP** na porta **19132**:

1. **Fixar o IP Local do Celular (Reserva de DHCP):**
   * Ao rodar `./start.sh`, anote o **IP Local** exibido (ex: `192.168.1.50`).
   * No painel do seu roteador (`192.168.0.1` ou `192.168.1.1`), acesse **Rede Local (LAN) > Reserva de DHCP** e vincule o endereço MAC do celular a esse IP.

2. **Abrir a Porta 19132 (UDP):**
   * Acesse **Redirecionamento de Portas / Port Forwarding / Servidor Virtual**.
   * Crie a regra:
     * **Porta Externa:** `19132`
     * **Porta Interna:** `19132`
     * **Protocolo:** `UDP` (ou `TCP/UDP`)
     * **IP Destino:** o IP local fixado do celular.

3. **Como os jogadores entram no Minecraft Bedrock:**
   * **Celular (Android/iOS) e Windows 10/11:** Abra o Minecraft > **Jogar** > aba **Servidores** > **Adicionar Servidor**, insira o **IP Público** exibido no Termux e mantenha a porta **19132**.
   * **Mesma rede Wi-Fi:** O servidor aparece automaticamente na aba **Amigos** como partida LAN.
   * **Consoles (PS4/PS5, Xbox, Switch):** Utilize aplicativos de redirecionamento de LAN (como *BedrockTogether* no celular) apontando para o **IP Público** e porta **19132**.

4. **Evitar suspensão no Android 12+:**
   * Em **Configurações > Bateria > Termux**, marque **Sem restrições**.
   * Na tela de aplicativos recentes, toque no ícone do Termux e ative o **cadeado (Bloquear app)**.
