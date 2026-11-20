#pragma once

#include <wlroots.h>
#include <wayland-server-core.h>
#include <stdbool.h>

struct qt_compositor;
struct qt_output;
struct qt_view;
struct qt_workspace;
struct qt_theme;

enum qt_view_type {
  QT_VIEW_XDG_SHELL,
  QT_VIEW_XWAYLAND,
  QT_VIEW_LAYER_SHELL,
};

struct qt_view {
  struct qt_compositor *compositor;
  enum qt_view_type type;
  struct wlr_surface *surface;
  struct wlr_box geometry;
  bool mapped;
  bool fullscreen;
  struct qt_workspace *workspace;
  struct wl_list link; // compositor->views
};

struct qt_output {
  struct qt_compositor *compositor;
  struct wlr_output *wlr_output;
  struct wl_listener frame;
  struct wl_listener destroy;
  struct wl_list link;
};

struct qt_workspace {
  struct qt_compositor *compositor;
  int index;
  struct wl_list views; // qt_view::link
  struct qt_view *focused_view;
  struct wl_list link;
};

struct qt_theme {
  struct {
    float r, g, b, a;
  } bg, border, border_focused, text, accent;
  const char *name;
  const char *wallpaper_path;
};

struct qt_compositor {
  struct wl_display *display;
  struct wlr_backend *backend;
  struct wlr_renderer *renderer;
  struct wlr_allocator *allocator;
  struct wlr_compositor *wlr_compositor;
  struct wlr_subcompositor *subcompositor;
  struct wlr_data_device_manager *data_device_manager;
  struct wlr_output_manager_v1 *output_manager;
  struct wlr_foreign_toplevel_manager_v1 *foreign_toplevel_manager;
  struct wlr_xwayland *xwayland;
  struct wlr_xcursor_manager *xcursor_manager;
  struct wlr_seat *seat;
  struct wlr_input_method_manager_v2 *input_method_manager;
  struct wlr_text_input_manager_v3 *text_input_manager;
  struct wlr_layer_shell_v1 *layer_shell;
  struct wlr_foreign_toplevel_manager_v1 *foreign_toplevel_manager;

  struct wl_list outputs;      // qt_output::link
  struct wl_list views;        // qt_view::link
  struct wl_list workspaces;   // qt_workspace::link
  struct qt_workspace *current_workspace;

  struct qt_theme themes[5];
  int current_theme;

  struct wl_listener new_output;
  struct wl_listener new_input;
  struct wl_listener new_xdg_surface;
  struct wl_listener new_xwayland_surface;
  struct wl_listener new_layer_surface;
  struct wl_listener seat_request_cursor;
  struct wl_listener seat_request_set_selection;
};

struct qt_compositor *compositor_create(struct wl_display *display);
void compositor_destroy(struct qt_compositor *compositor);
int compositor_run(struct qt_compositor *compositor);

void output_init(struct qt_compositor *compositor);
void view_init(struct qt_compositor *compositor);
void workspace_init(struct qt_compositor *compositor);
void input_init(struct qt_compositor *compositor);
void themes_init(struct qt_compositor *compositor);
void ipc_init(struct qt_compositor *compositor);

struct qt_view *view_at(struct qt_compositor *compositor, double lx, double ly);
void view_focus(struct qt_view *view, struct wlr_surface *surface);
void view_close(struct qt_view *view);
void view_map(struct qt_view *view);
void view_unmap(struct qt_view *view);

void workspace_switch(struct qt_compositor *compositor, int index);
void workspace_add_view(struct qt_workspace *ws, struct qt_view *view);
void workspace_remove_view(struct qt_workspace *ws, struct qt_view *view);

void theme_apply(struct qt_compositor *compositor, int theme_index);
void theme_render_bg(struct qt_compositor *compositor, struct qt_output *output);