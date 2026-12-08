# 📱 Termux Minecraft Bedrock Server (ARM64 Nativo & Auto-RAM)

Script automatizado em Bash para criar, configurar e rodar um servidor de **Minecraft Bedrock Edition** (Android, iOS, Windows 10/11 e Consoles) diretamente no celular via **Termux**.

Utiliza núcleo estável **PaperMC ARM64** (rodando em **Java 25**) combinado com **GeyserMC + Floodgate + ViaVersion**, garantindo suporte nativo à porta **19132 (UDP)**, autenticação via Xbox Live (sem precisar de conta Java), pré-geração de mapa com **Chunky** e detecção automática de RAM (proteção anti-crash).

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

> Durante a instalação, o script instala o **Java 25**, baixa a versão estável mais recente do PaperMC, configura o GeyserMC + Floodgate, pré-gera o mapa e sugere a RAM segura automaticamente (basta pressionar **ENTER** para confirmar).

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

Diferente da edição Java (que usa TCP 25565), o **Minecraft Bedrock** utiliza exclusivamente o protocolo **UDP** na porta **19132**.

### 1. Fixar o IP Local e Desativar MAC Aleatório (Android 12/13/14/15)

O Android 15 bloqueia aplicativos de lerem o IP via terminal e altera o endereço MAC por padrão, o que pode fazer o celular trocar de IP local e quebrar o redirecionamento:

1. Abra **Configurações > Conexões (ou Rede e Internet) > Wi-Fi** e toque na **engrenagem** da sua rede.
2. Toque em **Ver mais** e mude **Tipo de endereço MAC** de *MAC aleatório* para **MAC do telefone**.
3. Mude **Definições de IP** de *DHCP* para **Estático** e preencha:
   * **Endereço IP:** escolha um IP livre na faixa do roteador (ex: `192.168.15.50` para Vivo ou `192.168.1.50` para outros).
   * **Gateway:** o IP do seu roteador (ex: `192.168.15.1` na Vivo, `192.168.0.1` ou `192.168.1.1`).
   * **Comprimento do prefixo de rede:** `24`
   * **DNS 1:** `1.1.1.1` | **DNS 2:** `8.8.8.8`

### 2. Abrir a Porta 19132 (UDP) no Roteador

1. Acesse o painel do roteador pelo navegador (ex: `192.168.15.1/padrao` para **Vivo Box / Vivo Fibra**, ou `192.168.0.1` / `192.168.1.1`) e entre com usuário `admin` e a senha da etiqueta do aparelho.
2. Vá em **Configurações > Redirecionamento de Portas** (ou **NAT / Port Forwarding / Servidor Virtual**).
3. Crie a regra:
   * **Nome da Regra:** `mine`
   * **Protocolo:** **`UDP`** (ou `TCP/UDP` — nunca deixe apenas TCP)
   * **Porta Externa:** `19132`
   * **Porta Interna:** `19132`
   * **IP Externo:** **deixe em branco** (preencher bloqueia a entrada de amigos)
   * **IP Interno / Destino:** o IP estático fixado no celular (ex: `192.168.15.50`).

### 3. Como Conectar (Você vs. Seus Amigos) e Evitar Erro "Terracotta"

* **No seu celular (mesmo Wi-Fi do servidor):**
  * **NÃO use o IP Público** no seu celular, pois roteadores residenciais (como o Vivo Box) bloqueiam *NAT Loopback* (tráfego que sai e volta para o mesmo IP público), causando o erro **Terracotta**.
  * Conecte usando o **IP Local estático** do celular (`192.168.x.x`, porta `19132`) ou entre pela aba **Amigos** (partida LAN).
* **Para seus amigos (de fora da sua rede):**
  * Passe o **IP Público** exibido ao rodar `./start.sh` e a porta **`19132`**.
  * *Atenção ao IP Dinâmico:* Operadoras residenciais (como a Vivo) trocam o IP público sempre que o roteador reinicia. Se seus amigos voltarem a receber erro **Terracotta**, verifique o novo IP Público exibido no `./start.sh`.
* **Consoles (PS4/PS5, Xbox, Switch):**
  * Utilize aplicativos de redirecionamento de LAN (como *BedrockTogether* no celular) apontando para o **IP Público** e porta `19132`.

### 4. Endereço Fixo Gratuito (Opcional - DuckDNS)

Para não precisar enviar um IP novo aos seus amigos toda vez que o roteador reiniciar:

1. Crie uma conta gratuita em **duckdns.org**, registre um subdomínio (ex: `meumine.duckdns.org`) e copie seu **Token**.
2. Edite o arquivo `~/mc-bedrock/start.sh` (`nano ~/mc-bedrock/start.sh`), remova o `#` da linha do `duckdns.org` e coloque seu subdomínio e token.
3. Passe `meumine.duckdns.org` (porta `19132`) para seus amigos.

### 5. Evitar Suspensão de Rede no Android 12+

* Em **Configurações > Bateria > Termux**, marque **Sem restrições** (evita que o Android corte pacotes UDP quando a tela apaga).
* Na tela de aplicativos recentes, toque no ícone do Termux e ative o **cadeado (Bloquear app)**.

## 🔧 Solução de Problemas Comuns

* **Erro "Terracotta" ao tentar entrar:**
  1. Confirme se `plugins/Geyser-Spigot/config.yml` está com `auth-type: floodgate` (o `install.sh` já configura isso automaticamente).
  2. Verifique se você não está tentando entrar pelo **IP Público** estando conectado no mesmo Wi-Fi do servidor (use o IP local `192.168.x.x`).
  3. Confira no painel do roteador (**Status > WAN**) se o **Endereço IPv4 WAN** é igual ao **IP Público** mostrado no Termux. Se o IP WAN começar com `100.64.x.x` a `100.127.x.x`, sua operadora utiliza **CGNAT** (bloqueio de portas na rede externa).
* **Avisos sobre `oshi`, `libudev`, `spark` ou `NetherNet` no log:**
  * São normais no Android/Termux porque o sistema bloqueia leitura direta de hardware Linux. O servidor Bedrock funciona normalmente via protocolo RakNet (UDP 19132) sem essas bibliotecas.
