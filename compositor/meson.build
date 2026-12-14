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

# Executable
executable('quintuplets-compositor',
  compositor_sources,
  dependencies: [
    wlroots_dep,
    wayland_server_dep,
    xkbcommon_dep,
    libinput_dep,
    seat_dep
  ],
  install: true,
  install_dir: '/usr/bin'
)

# Theme data files installed to /usr/share/quintuplets/themes
foreach theme : ['ichika', 'nino', 'miku', 'yotsuba', 'itsuki']
  theme_data = configure_file(
    input: 'themes/@0@.json'.format(theme),
    output: '@0@.json'.format(theme)
  )
  install_data(theme_data, install_dir: '/usr/share/quintuplets/themes')
endforeach
