/* X11/XWayland client-side titlebar helper for Prompt on Linux.
 * Disables compositor/server decorations on this process's top-level windows and forwards
 * titlebar drag, edge-resize, minimize and maximize requests to the EWMH window manager.
 */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <xcb/xcb.h>

#define PROMPT_CSD_MOVE 8

static xcb_connection_t *g_conn = NULL;
static xcb_screen_t *g_screen = NULL;

static int csd_ensure(void) {
    if (g_conn) return g_screen != NULL;
    int screen_num = 0;
    g_conn = xcb_connect(NULL, &screen_num);
    if (!g_conn || xcb_connection_has_error(g_conn)) {
        if (g_conn) xcb_disconnect(g_conn);
        g_conn = NULL;
        return 0;
    }
    xcb_screen_iterator_t it = xcb_setup_roots_iterator(xcb_get_setup(g_conn));
    for (int i = 0; i < screen_num && it.rem; i++) xcb_screen_next(&it);
    g_screen = it.data;
    if (!g_screen) {
        xcb_disconnect(g_conn);
        g_conn = NULL;
        return 0;
    }
    return 1;
}

static xcb_atom_t csd_atom(const char *name) {
    xcb_intern_atom_reply_t *r = xcb_intern_atom_reply(
        g_conn, xcb_intern_atom(g_conn, 0, (uint16_t)strlen(name), name), NULL);
    xcb_atom_t a = r ? r->atom : XCB_ATOM_NONE;
    free(r);
    return a;
}

static int csd_window_is_ours(xcb_atom_t pid_atom, xcb_window_t w) {
    xcb_get_property_reply_t *r = xcb_get_property_reply(
        g_conn, xcb_get_property(g_conn, 0, w, pid_atom, XCB_ATOM_CARDINAL, 0, 1), NULL);
    if (!r) return 0;
    int ours = 0;
    if (xcb_get_property_value_length(r) >= 4) {
        uint32_t *v = (uint32_t *)xcb_get_property_value(r);
        ours = v[0] == (uint32_t)getpid();
    }
    free(r);
    return ours;
}

/* Collects our top-level client windows (direct root children; one nested level for frame windows). */
static int csd_collect(xcb_window_t *out, int cap) {
    int n = 0;
    xcb_atom_t pid_atom = csd_atom("_NET_WM_PID");
    if (pid_atom == XCB_ATOM_NONE) return 0;
    xcb_query_tree_reply_t *tree = xcb_query_tree_reply(
        g_conn, xcb_query_tree(g_conn, g_screen->root), NULL);
    if (!tree) return 0;
    int len = xcb_query_tree_children_length(tree);
    xcb_window_t *kids = xcb_query_tree_children(tree);
    for (int i = 0; i < len && n < cap; i++) {
        xcb_window_t w = kids[i];
        if (csd_window_is_ours(pid_atom, w)) {
            out[n++] = w;
            continue;
        }
        xcb_query_tree_reply_t *sub = xcb_query_tree_reply(
            g_conn, xcb_query_tree(g_conn, w), NULL);
        if (!sub) continue;
        int slen = xcb_query_tree_children_length(sub);
        xcb_window_t *skids = xcb_query_tree_children(sub);
        for (int j = 0; j < slen && n < cap; j++) {
            if (csd_window_is_ours(pid_atom, skids[j])) out[n++] = skids[j];
        }
        free(sub);
    }
    free(tree);
    return n;
}

/* Picks the matching window whose root-space geometry contains the pointer, else the first. */
static xcb_window_t csd_target_window(void) {
    xcb_window_t wins[8];
    int n = csd_collect(wins, 8);
    if (n <= 0) return XCB_WINDOW_NONE;
    xcb_query_pointer_reply_t *qp = xcb_query_pointer_reply(
        g_conn, xcb_query_pointer(g_conn, g_screen->root), NULL);
    if (qp) {
        int16_t px = qp->root_x, py = qp->root_y;
        for (int i = 0; i < n; i++) {
            xcb_translate_coordinates_reply_t *tr = xcb_translate_coordinates_reply(
                g_conn, xcb_translate_coordinates(g_conn, wins[i], g_screen->root, 0, 0), NULL);
            if (!tr) continue;
            xcb_get_geometry_reply_t *geo = xcb_get_geometry_reply(
                g_conn, xcb_get_geometry(g_conn, wins[i]), NULL);
            int inside = geo && px >= tr->dst_x && py >= tr->dst_y
                && px < tr->dst_x + geo->width && py < tr->dst_y + geo->height;
            free(geo);
            free(tr);
            if (inside) {
                xcb_window_t hit = wins[i];
                free(qp);
                return hit;
            }
        }
        free(qp);
    }
    return wins[0];
}

static xcb_window_t csd_under_pointer(void) {
    return csd_target_window();
}

static int csd_send_moveresize(int direction) {
    if (!csd_ensure()) return 0;
    xcb_window_t w = csd_under_pointer();
    if (w == XCB_WINDOW_NONE) return 0;
    xcb_query_pointer_reply_t *qp = xcb_query_pointer_reply(
        g_conn, xcb_query_pointer(g_conn, g_screen->root), NULL);
    if (!qp) return 0;
    xcb_atom_t type = csd_atom("_NET_WM_MOVERESIZE");
    xcb_client_message_event_t ev;
    memset(&ev, 0, sizeof(ev));
    ev.response_type = XCB_CLIENT_MESSAGE;
    ev.format = 32;
    ev.window = w;
    ev.type = type;
    ev.data.data32[0] = (uint32_t)qp->root_x;
    ev.data.data32[1] = (uint32_t)qp->root_y;
    ev.data.data32[2] = (uint32_t)direction;
    ev.data.data32[3] = 1u; /* left button */
    ev.data.data32[4] = 1u; /* pointer source */
    free(qp);
    xcb_send_event(g_conn, 0, g_screen->root,
        XCB_EVENT_MASK_SUBSTRUCTURE_REDIRECT | XCB_EVENT_MASK_SUBSTRUCTURE_NOTIFY,
        (const char *)&ev);
    xcb_flush(g_conn);
    return 1;
}

/* Disables compositor decorations on every Prompt window. Returns how many were updated. */
int prompt_csd_apply(void) {
    if (!csd_ensure()) return 0;
    xcb_window_t wins[8];
    int n = csd_collect(wins, 8);
    if (n <= 0) return 0;
    xcb_atom_t motif = csd_atom("_MOTIF_WM_HINTS");
    if (motif == XCB_ATOM_NONE) return 0;
    for (int i = 0; i < n; i++) {
        /* MWM_HINTS_DECORATIONS (2) | functions=0 | decorations=0. */
        uint32_t hints[5] = { 2u, 0u, 0u, 0u, 0u };
        xcb_change_property(g_conn, XCB_PROP_MODE_REPLACE, wins[i], motif, motif, 32, 5, hints);
    }
    xcb_flush(g_conn);
    return n;
}

/* Starts an interactive window move from the current pointer position. */
int prompt_csd_move(void) {
    return csd_send_moveresize(PROMPT_CSD_MOVE);
}

/* Starts an interactive edge resize: 0 TL, 1 T, 2 TR, 3 R, 4 BR, 5 B, 6 BL, 7 L. */
int prompt_csd_resize(int edge) {
    if (edge < 0 || edge > 7) return 0;
    return csd_send_moveresize(edge);
}

/* Toggles maximized state on the window under the pointer. */
int prompt_csd_toggle_maximize(void) {
    if (!csd_ensure()) return 0;
    xcb_window_t w = csd_under_pointer();
    if (w == XCB_WINDOW_NONE) return 0;
    xcb_atom_t type = csd_atom("_NET_WM_STATE");
    xcb_atom_t vert = csd_atom("_NET_WM_STATE_MAXIMIZED_VERT");
    xcb_atom_t horz = csd_atom("_NET_WM_STATE_MAXIMIZED_HORZ");
    xcb_client_message_event_t ev;
    memset(&ev, 0, sizeof(ev));
    ev.response_type = XCB_CLIENT_MESSAGE;
    ev.format = 32;
    ev.window = w;
    ev.type = type;
    ev.data.data32[0] = 2u; /* _NET_WM_STATE_TOGGLE */
    ev.data.data32[1] = vert;
    ev.data.data32[2] = horz;
    ev.data.data32[3] = 1u; /* source: application */
    ev.data.data32[4] = 0u;
    xcb_send_event(g_conn, 0, g_screen->root,
        XCB_EVENT_MASK_SUBSTRUCTURE_REDIRECT | XCB_EVENT_MASK_SUBSTRUCTURE_NOTIFY,
        (const char *)&ev);
    xcb_flush(g_conn);
    return 1;
}

/* Iconifies the window under the pointer (ICCCM WM_CHANGE_STATE / IconicState). */
int prompt_csd_minimize(void) {
    if (!csd_ensure()) return 0;
    xcb_window_t w = csd_under_pointer();
    if (w == XCB_WINDOW_NONE) return 0;
    xcb_atom_t type = csd_atom("WM_CHANGE_STATE");
    xcb_client_message_event_t ev;
    memset(&ev, 0, sizeof(ev));
    ev.response_type = XCB_CLIENT_MESSAGE;
    ev.format = 32;
    ev.window = w;
    ev.type = type;
    ev.data.data32[0] = 3u; /* IconicState */
    xcb_send_event(g_conn, 0, g_screen->root,
        XCB_EVENT_MASK_SUBSTRUCTURE_REDIRECT | XCB_EVENT_MASK_SUBSTRUCTURE_NOTIFY,
        (const char *)&ev);
    xcb_flush(g_conn);
    return 1;
}
