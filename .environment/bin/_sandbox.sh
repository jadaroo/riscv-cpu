# Общие настройки bwrap-песочницы. Подключается из обёрток, не запускать напрямую.
# Снаружи видно: вся система read-only, вместо $HOME — .environment/home,
# на запись — только каталог Projects/Fpga/quartus.

ENV_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_DIR="$(dirname "$ENV_DIR")"
FAKE_HOME="$ENV_DIR/home"
# Изнутри проекта остаёмся в текущей папке, чтобы работали относительные пути.
work_dir="$ROOT_DIR"
[[ "$PWD/" == "$ROOT_DIR/"* ]] && work_dir="$PWD"

sandbox_args=(
    --ro-bind / /
    --dev-bind /dev /dev
    --proc /proc
    --tmpfs /tmp
    --tmpfs /home
    --bind "$FAKE_HOME" "$HOME"
    --bind "$ROOT_DIR" "$ROOT_DIR"
    --tmpfs /run/user
    --dir "$XDG_RUNTIME_DIR"
    --setenv HOME "$HOME"
    --setenv XDG_CONFIG_HOME "$HOME/.config"
    --setenv XDG_CACHE_HOME "$HOME/.cache"
    --setenv XDG_DATA_HOME "$HOME/.local/share"
    --setenv XDG_STATE_HOME "$HOME/.local/state"
    --unsetenv DISPLAY
    --die-with-parent
    --chdir "$work_dir"
)
