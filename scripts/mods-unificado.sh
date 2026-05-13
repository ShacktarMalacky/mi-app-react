#!/data/data/com.termux/files/usr/bin/bash
# mods-unificado.sh - Reconstrucción de mods + Watchdog automático
# Uso: ./mods-unificado.sh [--config /ruta/config]

set -euo pipefail

# ============ CONFIGURACIÓN ============
CONFIG_FILE="${1:-.mods-config}"
MODSRC="${MODSRC:-$HOME/modsrc/cheatcodes}"
MINDU_MODS="${MINDU_MODS:-$HOME/storage/shared/Mindustry/mods}"
PKGNAME="${PKGNAME:-CheatCodesMod}"
LOGFILE="${LOGFILE:-$HOME/logs/mods.log}"

# ============ VALIDACIONES ============
check_dependencies() {
    local deps=("java" "javac" "node" "zip" "inotifywait")
    
    for cmd in "${deps[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "[ERROR] Falta instalar: $cmd"
            return 1
        fi
    done
}

check_directories() {
    if [[ ! -d "$MODSRC" ]]; then
        mkdir -p "$MODSRC" || {
            echo "[ERROR] No se pudo crear $MODSRC"
            return 1
        }
    fi
    
    mkdir -p "$MINDU_MODS" "$HOME/logs" || {
        echo "[ERROR] No se pudo crear directorios"
        return 1
    }
}

log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$level] $timestamp - $message" | tee -a "$LOGFILE"
}

# ============ RECONSTRUCCIÓN ============
rebuild_mods() {
    log_message "INFO" "Iniciando reconstrucción..."
    
    # Backup de seguridad (opcional)
    if [[ -f "$MINDU_MODS/$PKGNAME.zip" ]]; then
        cp "$MINDU_MODS/$PKGNAME.zip" "$MINDU_MODS/$PKGNAME.zip.bak"
        log_message "INFO" "Backup creado"
    fi
    
    # Limpiar solo archivos compilados, no fuentes
    rm -f "$MODSRC"/*.class "$MODSRC/bin"/* 2>/dev/null || true
    
    # Crear mod.json
    cat > "$MODSRC/mod.json" <<EOF
{
  "name": "$PKGNAME",
  "displayName": "Cheat Codes Mod",
  "author": "ShacktarMalacky",
  "description": "Mod de códigos de trucos para Mindustry",
  "version": "1.0.0"
}
EOF
    
    # Compilar Java si existen archivos
    if ls "$MODSRC"/*.java >/dev/null 2>&1; then
        mkdir -p "$MODSRC/bin"
        if javac "$MODSRC"/*.java -d "$MODSRC/bin" 2>&1; then
            log_message "INFO" "Compilación Java exitosa"
        else
            log_message "ERROR" "Fallo en compilación Java"
            return 1
        fi
    fi
    
    # Empaquetar
    cd "$MODSRC"
    if zip -r -q "$PKGNAME.zip" ./* -x "*.git*"; then
        mv "$PKGNAME.zip" "$MINDU_MODS/"
        chmod 644 "$MINDU_MODS/$PKGNAME.zip"
        log_message "INFO" "Reconstrucción completada exitosamente"
        return 0
    else
        log_message "ERROR" "Fallo al empaquetar ZIP"
        return 1
    fi
}

# ============ WATCHDOG ============
start_watchdog() {
    log_message "INFO" "Watchdog iniciado. Monitorando cambios..."
    
    while true; do
        if inotifywait -q -e create,modify,delete "$MODSRC" 2>/dev/null; then
            log_message "INFO" "Cambios detectados, reconstruyendo..."
            if ! rebuild_mods; then
                log_message "WARN" "Reconstrucción falló, reintentando..."
            fi
        else
            log_message "ERROR" "inotifywait falló"
            sleep 5  # Esperar antes de reintentar
        fi
    done
}

# ============ MAIN ============
main() {
    log_message "INFO" "=== Iniciando mods-unificado.sh ==="
    
    if ! check_dependencies; then
        log_message "ERROR" "Dependencias incompletas"
        exit 1
    fi
    
    if ! check_directories; then
        log_message "ERROR" "Error en directorios"
        exit 1
    fi
    
    # Primera reconstrucción
    if rebuild_mods; then
        # Iniciar watchdog en background
        start_watchdog &
        local watchdog_pid=$!
        log_message "INFO" "Watchdog PID: $watchdog_pid"
        
        # Mantener el script activo
        wait $watchdog_pid
    else
        log_message "ERROR" "Reconstrucción inicial falló"
        exit 1
    fi
}

# Trap para limpieza
trap 'log_message "WARN" "Script terminado"; exit 0' SIGTERM SIGINT

main "$@"
