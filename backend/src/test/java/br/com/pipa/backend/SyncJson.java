package br.com.pipa.backend;

import java.util.UUID;

/** Monta os itens do push no formato que o app envia. */
final class SyncJson {

    private SyncJson() {
    }

    static String board(UUID id, String title) {
        return """
                {"entity": "board", "op": "upsert", "id": "%1$s",
                 "board": {"id": "%1$s", "title": "%2$s", "defaultLayoutRows": 4, "defaultLayoutCols": 5,
                           "showActivityBar": true, "showSidebar": true, "sidebarRows": 4,
                           "createdAt": "2026-11-01T10:00:00Z"}}
                """.formatted(id, title);
    }

    static String page(UUID id, UUID boardId, String title, int sortOrder) {
        return """
                {"entity": "page", "op": "upsert", "id": "%1$s",
                 "page": {"id": "%1$s", "boardId": "%2$s", "title": "%3$s", "sortOrder": %4$d,
                          "bgColor": 4294967295, "layoutRows": null, "layoutCols": null}}
                """.formatted(id, boardId, title, sortOrder);
    }

    static String button(UUID id, UUID pageId, String text, int row, int col) {
        return button(id, pageId, text, row, col, null, null);
    }

    static String button(UUID id, UUID pageId, String text, int row, int col, UUID navigateTo, String imageRef) {
        return """
                {"entity": "button", "op": "upsert", "id": "%1$s",
                 "button": {"id": "%1$s", "pageId": "%2$s", "subPageIndex": 0, "gridRow": %4$d, "gridCol": %5$d,
                            "textDisplay": "%3$s", "textTts": null, "imageRef": %7$s,
                            "bgColor": 4294967040, "borderColor": null, "actionVocalize": true,
                            "actionNavigateToPageId": %6$s}}
                """.formatted(id, pageId, text, row, col,
                navigateTo == null ? "null" : quote(navigateTo),
                imageRef == null ? "null" : quote(imageRef));
    }

    private static String quote(Object value) {
        return "\"" + value + "\"";
    }

    static String sidebarButton(UUID id, UUID boardId, String text) {
        return """
                {"entity": "sidebarButton", "op": "upsert", "id": "%1$s",
                 "sidebarButton": {"id": "%1$s", "boardId": "%2$s", "sortOrder": 0, "textDisplay": "%3$s",
                                   "actionVocalize": true}}
                """.formatted(id, boardId, text);
    }

    static String delete(String entity, UUID id) {
        return """
                {"entity": "%s", "op": "delete", "id": "%s"}
                """.formatted(entity, id);
    }
}
