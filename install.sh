#!/data/data/com.termux/files/usr/bin/bash

# Cores para o terminal
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
CIANO='\033[0;36m'
VERMELHO='\033[0;31m'
NC='\033[0m'

echo -e "${VERDE}=== Instalador de Servidor Minecraft BEDROCK (Termux ARM64 + Auto-RAM) ===${NC}"

# 1. Atualizar pacotes do Termux
echo -e "${AMARELO}[1/8] Atualizando pacotes do Termux...${NC}"
pkg update -y && pkg upgrade -y

# 2. Instalar dependências essenciais
echo -e "${AMARELO}[2/8] Instalando Java 25, curl, jq, iproute2 e termux-api...${NC}"
pkg install -y openjdk-25 curl jq wget termux-api iproute2 netcat-openbsd

# 3. Criar diretórios do servidor e plugins
SERVER_DIR="$HOME/mc-bedrock"
mkdir -p "$SERVER_DIR/plugins"
cd "$SERVER_DIR" || exit

# 4. Baixar a versão mais recente do PaperMC (Fill API v3)
echo -e "${AMARELO}[3/8] Consultando Fill API v3 do PaperMC...${NC}"
USER_AGENT="TermuxMinecraftServer/1.0 (https://github.com/Lemekkk/sever-minecraft-mobile)"

LATEST_VERSION=$(curl -fsSL -A "$USER_AGENT" "https://fill.papermc.io/v3/projects/paper" | jq -r '[.versions | to_entries[].value[] | select(test("-(rc|pre|snapshot)"; "i") | not)][0]')
DOWNLOAD_URL=$(curl -fsSL -A "$USER_AGENT" "https://fill.papermc.io/v3/projects/paper/versions/${LATEST_VERSION}/builds/latest" | jq -r '.downloads["server:default"].url')

if [ -z "$DOWNLOAD_URL" ] || [ "$DOWNLOAD_URL" == "null" ]; then
    echo -e "${VERMELHO}Erro: Não foi possível obter o link de download do PaperMC.${NC}"
    exit 1
fi

echo -e "${VERDE}Baixando núcleo base PaperMC ${LATEST_VERSION}...${NC}"
curl -fL -A "$USER_AGENT" -o server.jar "$DOWNLOAD_URL"

if [ ! -f "server.jar" ] || [ "$(wc -c < server.jar)" -lt 1048576 ]; then
    echo -e "${VERMELHO}Falha ao baixar o server.jar (arquivo inválido ou corrompido).${NC}"
    rm -f server.jar
    exit 1
fi

# 5. Baixar GeyserMC, Floodgate, ViaVersion e Chunky
echo -e "${AMARELO}[4/8] Baixando módulos Bedrock (GeyserMC, Floodgate, ViaVersion) e Chunky...${NC}"

# Geyser-Spigot (Ponte nativa UDP 19132 para clientes Bedrock)
curl -o plugins/Geyser-Spigot.jar -L "https://download.geysermc.org/v2/projects/geyser/versions/latest/builds/latest/downloads/spigot"
if [ -f "plugins/Geyser-Spigot.jar" ]; then
    echo -e "${VERDE}GeyserMC instalado com sucesso!${NC}"
else
    echo -e "${VERMELHO}Erro crítico: Falha ao baixar o GeyserMC.${NC}"
    exit 1
fi

# Floodgate-Spigot (Autenticação Xbox Live sem exigir conta Java)
curl -o plugins/floodgate-spigot.jar -L "https://download.geysermc.org/v2/projects/floodgate/versions/latest/builds/latest/downloads/spigot"
if [ -f "plugins/floodgate-spigot.jar" ]; then
    echo -e "${VERDE}Floodgate instalado com sucesso!${NC}"
else
    echo -e "${VERMELHO}Erro crítico: Falha ao baixar o Floodgate.${NC}"
    exit 1
fi

# ViaVersion (Permite entrada de clientes Bedrock nas atualizações mais recentes)
VIA_URL=$(curl -s "https://api.modrinth.com/v2/project/viaversion/version?loaders=%5B%22paper%22%5D" | jq -r '.[0].files[0].url')
if [ -n "$VIA_URL" ] && [ "$VIA_URL" != "null" ]; then
    curl -o plugins/ViaVersion.jar -L "$VIA_URL"
    echo -e "${VERDE}ViaVersion instalado com sucesso!${NC}"
fi

# Chunky (Pré-geração de mapa para eliminar travamentos ao explorar)
CHUNKY_URL=$(curl -s "https://api.modrinth.com/v2/project/chunky/version?loaders=%5B%22paper%22%5D" | jq -r '.[0].files[0].url')
if [ -n "$CHUNKY_URL" ] && [ "$CHUNKY_URL" != "null" ]; then
    curl -o plugins/Chunky.jar -L "$CHUNKY_URL"
    echo -e "${VERDE}Chunky instalado com sucesso!${NC}"
fi

# 6. Aceitar EULA e gerar server.properties otimizado para Bedrock
echo -e "${AMARELO}[5/8] Aceitando EULA e configurando server.properties para Bedrock...${NC}"
echo "eula=true" > eula.txt

cat << EOF > server.properties
server-port=25565
online-mode=false
enforce-secure-profile=false
motd=Servidor Minecraft Bedrock hospedado no Android
max-players=10
view-distance=8
simulation-distance=6
spawn-protection=0
EOF

# 7. Detecção automática da RAM do celular e cálculo anti-crash
echo -e "${AMARELO}[6/8] Analisando memória RAM do dispositivo...${NC}"
TOTAL_RAM_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)

if [ "$TOTAL_RAM_MB" -ge 10000 ]; then
    PERFIL_APARELHO="12 GB ou mais"
    SAFE_RAM_MB=6144
    MAX_SAFE_MB=8192
elif [ "$TOTAL_RAM_MB" -ge 6500 ]; then
    PERFIL_APARELHO="8 GB"
    SAFE_RAM_MB=4096
    MAX_SAFE_MB=4608
elif [ "$TOTAL_RAM_MB" -ge 4500 ]; then
    PERFIL_APARELHO="6 GB"
    SAFE_RAM_MB=3072
    MAX_SAFE_MB=3584
elif [ "$TOTAL_RAM_MB" -ge 3000 ]; then
    PERFIL_APARELHO="4 GB"
    SAFE_RAM_MB=1536
    MAX_SAFE_MB=2048
else
    PERFIL_APARELHO="3 GB ou menos"
    SAFE_RAM_MB=1024
    MAX_SAFE_MB=1280
fi

echo -e "Perfil detectado: ${CIANO}${PERFIL_APARELHO}${NC} (${TOTAL_RAM_MB} MB disponíveis)"
echo -e "Alocação recomendada (sem crash): ${VERDE}${SAFE_RAM_MB} MB ($((SAFE_RAM_MB / 1024)) GB)${NC}"

read -p "Pressione ENTER para usar ${SAFE_RAM_MB}M ou digite um valor em MB: " USER_RAM_MB
USER_RAM_MB=${USER_RAM_MB:-$SAFE_RAM_MB}

if ! [[ "$USER_RAM_MB" =~ ^[0-9]+$ ]]; then
    USER_RAM_MB=$SAFE_RAM_MB
elif [ "$USER_RAM_MB" -gt "$MAX_SAFE_MB" ]; then
    echo -e "${VERMELHO}Ajustando para o teto seguro de ${MAX_SAFE_MB}M.${NC}"
    USER_RAM_MB=$MAX_SAFE_MB
fi

# Criar script de inicialização com Aikar's Flags
cat << EOF > start.sh
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock

LOCAL_IP=\$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
PUBLIC_IP=\$(curl -s --max-time 5 https://api.ipify.org)

echo "===================================================="
echo "Iniciando Servidor Minecraft BEDROCK (${USER_RAM_MB}MB RAM)"
echo "IP Local (Wi-Fi): \${LOCAL_IP:-Não detectado} | Porta: 19132"
echo "IP Público (Amigos): \${PUBLIC_IP:-Sem conexão} | Porta: 19132"
echo "===================================================="

java -Xms${USER_RAM_MB}M -Xmx${USER_RAM_MB}M -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 -jar server.jar --nogui

termux-wake-unlock
EOF

chmod +x start.sh

# 8. Primeira inicialização (gera configs do Geyser/Floodgate) + Pré-geração de ~750 chunks
echo -e "${AMARELO}[7/8] Gerando arquivos do Geyser/Floodgate e pré-gerando ~750 chunks...${NC}"
termux-wake-lock

PIPE=$(mktemp -u)
mkfifo "$PIPE"

java -Xms${USER_RAM_MB}M -Xmx${USER_RAM_MB}M -XX:+UseG1GC -jar server.jar --nogui < "$PIPE" > pregen.log 2>&1 &
SERVER_PID=$!
exec 3>"$PIPE"

echo -e "${CIANO}Iniciando mundo base e gerando arquivos de rede Bedrock...${NC}"
while ! grep -q "Done (" pregen.log 2>/dev/null; do
    sleep 2
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        echo -e "${VERMELHO}Erro ao iniciar o servidor durante a configuração inicial. Verifique pregen.log.${NC}"
        break
    fi
done

if kill -0 "$SERVER_PID" 2>/dev/null; then
    echo -e "${CIANO}Executando Chunky (raio 14c = 784 chunks ao redor do spawn)...${NC}"
    echo "chunky world world" >&3
    sleep 1
    echo "chunky center 0 0" >&3
    sleep 1
    echo "chunky radius 14c" >&3
    sleep 1
    echo "chunky start" >&3

    while ! grep -q "Task finished" pregen.log 2>/dev/null; do
        PROGRESS=$(grep -oP 'Processed: \d+ chunks \(\d+\.\d+\%\)' pregen.log | tail -n 1)
        if [ -n "$PROGRESS" ]; then
            echo -ne "\r${VERDE}Progresso: ${PROGRESS}${NC}   "
        fi
        sleep 3
        if ! kill -0 "$SERVER_PID" 2>/dev/null; then
            break
        fi
    done

    echo ""
    echo -e "${CIANO}Pré-geração concluída! Salvando e encerrando servidor base...${NC}"
    echo "stop" >&3
    wait "$SERVER_PID"
fi

exec 3>&-
rm -f "$PIPE"
termux-wake-unlock

# 9. Ajustar config.yml do GeyserMC para autenticação Floodgate nativa
echo -e "${AMARELO}[8/8] Configurando autenticação Xbox Live (Floodgate) no GeyserMC...${NC}"
GEYSER_CFG="$SERVER_DIR/plugins/Geyser-Spigot/config.yml"
if [ -f "$GEYSER_CFG" ]; then
    sed -i 's/auth-type: online/auth-type: floodgate/g' "$GEYSER_CFG"
    sed -i 's/motd1: "Geyser"/motd1: "Servidor Bedrock Mobile"/g' "$GEYSER_CFG"
    sed -i 's/motd2: "Another Geyser server."/motd2: "Hospedado no Android via Termux"/g' "$GEYSER_CFG"
fi

# 10. Resumo final de rede
LOCAL_IP=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
PUBLIC_IP=$(curl -s --max-time 5 https://api.ipify.org)

echo -e "${VERDE}====================================================${NC}"
echo -e "${VERDE}Tudo pronto! Servidor BEDROCK configurado com ${USER_RAM_MB}MB.${NC}"
echo -e "1. Fixe no roteador o IP local: ${CIANO}${LOCAL_IP:-192.168.x.x}${NC}"
echo -e "2. Libere a porta ${CIANO}19132 (Protocolo UDP)${NC} para esse IP."
echo -e "3. Passe aos jogadores Bedrock:"
echo -e "   - Endereço IP: ${CIANO}${PUBLIC_IP}${NC}"
echo -e "   - Porta: ${CIANO}19132${NC}"
echo -e "4. Inicie o servidor com: ${AMARELO}cd ~/mc-bedrock && ./start.sh${NC}"
echo -e "${VERDE}====================================================${NC}"
