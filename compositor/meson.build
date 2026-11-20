project('quintuplets-compositor', 'c',
  version: '1.0.0',
  default_options: [
    'warning_level=2',
    'werror=false',
    'c_std=c11',
    'buildtype=release',
    'strip=true'
  ]
)

# Dependencies
wlroots_dep = dependency('wlroots', version: '>=0.17.0')
wayland_client_dep = dependency('wayland-client')
wayland_server_dep = dependency('wayland-server')
xkbcommon_dep = dependency('xkbcommon')
libinput_dep = dependency('libinput')
pango_dep = dependency('pango')
cairo_dep = dependency('cairo')
gdk_pixbuf_dep = dependency('gdk-pixbuf-2.0')

# Seatd (libseat)
seat_dep = dependency('libseat', required: false)
if not seat_dep.found()
  seat_dep = cc.find_library('seat', required: false)
endif

# Sources
compositor_sources = files(
  'src/main.c',
  'src/compositor.c',
  'src/output.c',
  'src/input.c',
  'src/workspace.c',
  'src/themes.c',
  'src/ipc.c'
)

# Headers
compositor_headers = files(
  'include/compositor.h',
  'include/themes.h',
  'include/ipc.h'
)

# Executable
executable('quintuplets-compositor',
  compositor_sources,
  dependencies: [
    wlroots_dep,
    wayland_client_dep,
    wayland_server_dep,
    xkbcommon_dep,
    libinput_dep,
    pango_dep,
    cairo_dep,
    gdk_pixbuf_dep,
    seat_dep
  ],
  install: true,
  install_dir: '/usr/bin'
)

# Install headers
install_headers(compositor_headers, subdir: 'quintuplets')

# Theme data files
theme_data = configure_file(
  input: 'themes/ichika.json',
  output: 'ichika.json',
  install: true,
  install_dir: '/usr/share/quintuplets/themes'
)

theme_data = configure_file(
  input: 'themes/nino.json',
  output: 'nino.json',
  install: true,
  install_dir: '/usr/share/quintuplets/themes'
)

theme_data = configure_file(
  input: 'themes/miku.json',
  output: 'miku.json',
  install: true,
  install_dir: '/usr/share/quintuplets/themes'
)

theme_data = configure_file(
  input: 'themes/yotsuba.json',
  output: 'yotsuba.json',
  install: true,
  install_dir: '/usr/share/quintuplets/themes'
)

theme_data = configure_file(
  input: 'themes/itsuki.json',
  output: 'itsuki.json',
  install: true,
  install_dir: '/usr/share/quintuplets/themes'
)

# Desktop entry
desktop_file = configure_file(
  input: 'quintuplets-compositor.desktop.in',
  output: 'quintuplets-compositor.desktop',
  install: true,
  install_dir: '/usr/share/wayland-sessions'
)

# Systemd service
service_file = configure_file(
  input: 'quintuplets-compositor.service.in',
  output: 'quintuplets-compositor.service',
  install: true,
  install_dir: '/usr/lib/systemd/user'
)