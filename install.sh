#!/data/data/com.termux/files/usr/bin/bash

# Cores para o terminal
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
CIANO='\033[0;36m'
VERMELHO='\033[0;31m'
NC='\033[0m'

echo -e "${VERDE}=== Instalador de Servidor Minecraft (Auto-RAM + Pré-Geração de Mapa) ===${NC}"

# 1. Atualizar pacotes do Termux
echo -e "${AMARELO}[1/7] Atualizando pacotes do Termux...${NC}"
pkg update -y && pkg upgrade -y

# 2. Instalar dependências essenciais
echo -e "${AMARELO}[2/7] Instalando Java 21, curl, jq, iproute2 e termux-api...${NC}"
pkg install -y openjdk-21 curl jq wget termux-api iproute2 netcat-openbsd

# 3. Criar diretórios do servidor e plugins
SERVER_DIR="$HOME/mc-server"
mkdir -p "$SERVER_DIR/plugins"
cd "$SERVER_DIR" || exit

# 4. Baixar a versão mais recente do PaperMC via API oficial
echo -e "${AMARELO}[3/7] Consultando API do PaperMC...${NC}"
LATEST_VERSION=$(curl -s https://api.papermc.io/v2/projects/paper | jq -r '.versions[-1]')
LATEST_BUILD=$(curl -s "https://api.papermc.io/v2/projects/paper/versions/${LATEST_VERSION}" | jq -r '.builds[-1]')
JAR_NAME="paper-${LATEST_VERSION}-${LATEST_BUILD}.jar"
DOWNLOAD_URL="https://api.papermc.io/v2/projects/paper/versions/${LATEST_VERSION}/builds/${LATEST_BUILD}/downloads/${JAR_NAME}"

echo -e "${VERDE}Baixando Minecraft ${LATEST_VERSION} (Build ${LATEST_BUILD})...${NC}"
curl -o server.jar -L "$DOWNLOAD_URL"

if [ ! -f "server.jar" ]; then
    echo -e "${VERMELHO}Falha ao baixar o server.jar. Verifique sua conexão.${NC}"
    exit 1
fi

# 5. Baixar plugin Chunky para pré-geração do mapa
echo -e "${AMARELO}[4/7] Baixando plugin Chunky para pré-gerar o mapa...${NC}"
CHUNKY_URL=$(curl -s "https://api.modrinth.com/v2/project/chunky/version?loaders=%5B%22paper%22%5D" | jq -r '.[0].files[0].url')
if [ -n "$CHUNKY_URL" ] && [ "$CHUNKY_URL" != "null" ]; then
    curl -o plugins/Chunky.jar -L "$CHUNKY_URL"
    echo -e "${VERDE}Chunky instalado com sucesso!${NC}"
else
    echo -e "${VERMELHO}Aviso: Não foi possível baixar o Chunky automaticamente.${NC}"
fi

# 6. Aceitar EULA e gerar server.properties otimizado
echo -e "${AMARELO}[5/7] Aceitando EULA e configurando server.properties...${NC}"
echo "eula=true" > eula.txt

cat << EOF > server.properties
server-port=25565
online-mode=true
motd=Servidor Minecraft hospedado no Android via Termux
max-players=10
view-distance=8
simulation-distance=6
EOF

# 7. Detecção automática da RAM do celular e cálculo anti-crash
echo -e "${AMARELO}[6/7] Analisando memória RAM do dispositivo...${NC}"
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
echo "Iniciando Minecraft ${LATEST_VERSION} com ${USER_RAM_MB}MB de RAM"
echo "IP Local (Roteador): \${LOCAL_IP:-Não detectado}"
echo "IP Público (Amigos): \${PUBLIC_IP:-Sem conexão}:25565"
echo "===================================================="

java -Xms${USER_RAM_MB}M -Xmx${USER_RAM_MB}M -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 -jar server.jar --nogui

termux-wake-unlock
EOF

chmod +x start.sh

# 8. Pré-geração automática de ~750 chunks (raio de 14 chunks = 784 chunks)
echo -e "${AMARELO}[7/7] Pré-gerando ~750 chunks do mapa (aguarde alguns minutos)...${NC}"
termux-wake-lock

PIPE=$(mktemp -u)
mkfifo "$PIPE"

java -Xms${USER_RAM_MB}M -Xmx${USER_RAM_MB}M -XX:+UseG1GC -jar server.jar --nogui < "$PIPE" > pregen.log 2>&1 &
SERVER_PID=$!
exec 3>"$PIPE"

# Aguarda o servidor terminar de carregar o mundo inicial
echo -e "${CIANO}Iniciando mundo base...${NC}"
while ! grep -q "Done (" pregen.log 2>/dev/null; do
    sleep 2
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        echo -e "${VERMELHO}Erro ao iniciar o servidor durante a pré-geração. Verifique pregen.log.${NC}"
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

    # Aguarda a conclusão da pré-geração
    while ! grep -q "Task finished" pregen.log 2>/dev/null; do
        PROGRESS=$(grep -oP 'Processed: \d+ chunks \(\d+\.\d+%\)' pregen.log | tail -n 1)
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

# 9. Resumo final de rede
LOCAL_IP=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
PUBLIC_IP=$(curl -s --max-time 5 https://api.ipify.org)

echo -e "${VERDE}====================================================${NC}"
echo -e "${VERDE}Tudo pronto! Mapa pré-gerado (~750 chunks) e ${USER_RAM_MB}MB configurados.${NC}"
echo -e "1. Fixe no roteador o IP local: ${CIANO}${LOCAL_IP:-192.168.x.x}${NC}"
echo -e "2. Libere a porta ${CIANO}25565 (TCP/UDP)${NC} para esse IP."
echo -e "3. Passe aos jogadores: ${CIANO}${PUBLIC_IP}:25565${NC}"
echo -e "4. Inicie o servidor para jogar com: ${AMARELO}cd ~/mc-server && ./start.sh${NC}"
echo -e "${VERDE}====================================================${NC}"
