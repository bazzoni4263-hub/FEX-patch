#!/system/bin/sh
# Install a patched FEX build into DroidDeck's Linux filesystem. NEEDS ROOT. UNTESTED.
# DroidDeck only accepts FEX builds from its own catalog, so without root this cannot be done.
#
#   adb push fex.tar install-fex-root.sh /data/local/tmp/
#   adb shell su -c "sh /data/local/tmp/install-fex-root.sh /data/local/tmp/fex.tar"
#
# Keeps the existing .droiddeck-tag, so DroidDeck keeps these files until its catalog moves to a newer FEX
# build (then it downloads that one over them, and the old-kernel crash is back). A backup of every file
# replaced is written next to the tar. To undo: tar -C $APP -xf <backup>/old.tar
PKG=com.droiddeck.launcher
APP=/data/data/$PKG/files/linuxfs
TAR=${1:-/data/local/tmp/fex.tar}
TMP=/data/local/tmp

[ "$(id -u)" = 0 ] || { echo "run as root (su)"; exit 1; }
[ -f "$TAR" ] || { echo "no archive at $TAR"; exit 1; }
[ -x "$APP/usr/local/bin/FEX" ] || { echo "DroidDeck's FEX not found at $APP: run an x86-64 Steam session once first"; exit 1; }
[ -f "$APP/usr/local/share/fex-emu/.droiddeck-tag" ] || { echo "no .droiddeck-tag: not a DroidDeck-installed FEX"; exit 1; }

OWNER=$(stat -c %u "$APP/usr/local/bin/FEX")
am force-stop $PKG

BK=$TMP/fex-backup-$(date +%s)
mkdir -p "$BK" || exit 1
tar -tf "$TAR" | sed 's#^\./##' | grep -v '/$' > "$BK/files" || exit 1

# back up what exists
(cd "$APP" && while IFS= read -r f; do [ -e "$f" ] || [ -L "$f" ] && echo "$f"; done < "$BK/files" > "$BK/existing")
(cd "$APP" && tar -cf "$BK/old.tar" -T "$BK/existing") || { echo "backup failed, nothing changed"; exit 1; }
echo "backup: $BK/old.tar ($(wc -l < "$BK/existing") files)"

tar -C "$APP" -xf "$TAR" || { echo "extract failed; restoring"; tar -C "$APP" -xf "$BK/old.tar"; exit 1; }

# files made by root need the app's owner and SELinux label
(cd "$APP" && while IFS= read -r f; do chown -h "$OWNER:$OWNER" "$f" 2>/dev/null; done < "$BK/files")
restorecon -R "$APP/usr/local" 2>/dev/null || echo "note: restorecon not available"

echo "installed. Tag kept: $(cat "$APP/usr/local/share/fex-emu/.droiddeck-tag")"
echo "start an x86-64 Steam session now."
