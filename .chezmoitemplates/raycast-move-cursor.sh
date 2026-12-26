set -eu

if [ -x /opt/homebrew/bin/cliclick ]; then
  cliclick=/opt/homebrew/bin/cliclick
elif [ -x /usr/local/bin/cliclick ]; then
  cliclick=/usr/local/bin/cliclick
else
  echo 'Install cliclick with: brew install cliclick' >&2
  exit 1
fi

# A deeplink opens asynchronously. Pointer drift or a failed position read
# must never count as a successful display change.
position=$(/usr/bin/osascript -l JavaScript - "$direction" <<'JS'
ObjC.import("AppKit")
ObjC.import("CoreGraphics")

function pointer() {
  const event = $.CGEventCreate(null)
  if (!event) throw Error("Cannot read cursor position")
  return $.CGEventGetLocation(event)
}

function contains({origin, size}, {x, y}) {
  return x >= origin.x && x < origin.x + size.width &&
         y >= origin.y && y < origin.y + size.height
}

function run([direction]) {
  // Match the display order and relative placement used by Move Cursor Displays.
  const screens = $.NSScreen.screens.js.map(screen =>
    $.CGDisplayBounds(screen.deviceDescription.objectForKey("NSScreenNumber").unsignedIntValue)
  ).sort((a, b) => a.origin.x - b.origin.x || a.origin.y - b.origin.y)

  const start = pointer()
  const index = screens.findIndex(screen => contains(screen, start))
  if (index < 0 || screens.length < 2) throw Error("No destination display")

  const source = screens[index]
  const step = direction === "next" ? 1 : -1
  const target = screens[(index + step + screens.length) % screens.length]
  const x = (start.x - source.origin.x) / source.size.width
  const y = (start.y - source.origin.y) / source.size.height
  const expectedX = target.origin.x + Math.min(x * target.size.width, target.size.width - 1)
  const expectedY = target.origin.y + Math.min(y * target.size.height, target.size.height - 1)

  const url = "raycast://extensions/johnwick/move-cursor-next-display/move-cursor-" + direction + "-display"
  if (!$.NSWorkspace.sharedWorkspace.openURL($.NSURL.URLWithString(url))) {
    throw Error("Could not open the Raycast deeplink")
  }

  const deadline = Date.now() + 3000
  while (Date.now() < deadline) {
    delay(0.05)
    const p = pointer()
    if (contains(target, p) && !contains(source, p) &&
        Math.abs(p.x - expectedX) <= 2 && Math.abs(p.y - expectedY) <= 2) {
      // cliclick treats bare negative coordinates as relative offsets.
      const absolute = n => (n < 0 ? "=" : "") + Math.floor(n)
      return absolute(p.x) + "," + absolute(p.y)
    }
  }
  throw Error("Cursor did not reach the expected display. Check the extension and deeplink permission.")
}
JS
)

# Click the verified location, even if the pointer drifts as cliclick starts.
exec "$cliclick" "c:$position"
