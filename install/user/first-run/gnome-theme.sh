# The theme is applied before there is a session, so its light or dark mode
# is set here, once dconf is up. Forcing Adwaita-dark left a light theme with
# dark libadwaita apps until the next switch. No bus yet means retry next login.
if [[ -z ${DBUS_SESSION_BUS_ADDRESS:-} ]]; then
  echo "omarchy: no session bus yet; the GNOME theme will retry next login" >&2
  exit 1
fi

exec omarchy-theme-set-gnome
