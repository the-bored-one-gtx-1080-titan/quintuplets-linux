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

# Dependencies — only wlroots, wayland-server, xkbcommon, plus optional libinput/libseat.
wlroots_dep = dependency('wlroots', version: '>=0.17.0')
wayland_server_dep = dependency('wayland-server')
xkbcommon_dep = dependency('xkbcommon')

libinput_dep = dependency('libinput', required: false)
seat_dep = dependency('libseat', required: false)

# Sources — start from wlroots tinywl.c (wlroots 0.17.4).
compositor_sources = files(
  'src/main.c'
)

# Generate xdg-shell-protocol.h with wayland-scanner (wlroots builds it but
# does not install it; quintuplets-compositor needs it for wlr_xdg_shell.h).
wayland_scanner = find_program('wayland-scanner', native: true)
xdg_shell_xml = files('xdg-shell.xml')
xdg_shell_protocol_h = custom_target('xdg-shell-protocol-h',
  input: xdg_shell_xml,
  output: 'xdg-shell-protocol.h',
  command: [wayland_scanner, 'server-header', '@INPUT@', '@OUTPUT@'],
)

# Executable
executable('quintuplets-compositor',
  compositor_sources + [xdg_shell_protocol_h],
  dependencies: [
    wlroots_dep,
    wayland_server_dep,
    xkbcommon_dep,
    libinput_dep,
    seat_dep
  ],
  c_args: ['-DWLR_USE_UNSTABLE'],
  install: true,
  install_dir: '/usr/bin'
)

# Theme data files installed to /usr/share/quintuplets/themes
foreach theme : ['ichika', 'nino', 'miku', 'yotsuba', 'itsuki']
  install_data('themes/@0@.json'.format(theme),
    install_dir: '/usr/share/quintuplets/themes')
endforeach
