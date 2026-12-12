package br.com.pipa.backend.content;

import java.nio.ByteBuffer;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

import br.com.pipa.backend.common.ApiException;
import br.com.pipa.backend.content.dto.BoardContent;
import br.com.pipa.backend.content.dto.ButtonDto;
import br.com.pipa.backend.content.dto.PageDto;
import br.com.pipa.backend.content.dto.SidebarButtonDto;
import br.com.pipa.backend.image.ImageService;
import tools.jackson.databind.json.JsonMapper;

/**
 * Gera o arquivo .pipa no mesmo formato do app (export_service.dart / import_service.dart):
 * {@code "PIPA" + 0x01 + IV(16) + AES-256-CBC/PKCS7(JSON UTF-8)}, com a chave PIPA_EXPORT_KEY.
 */
@Component
public class PipaExporter {

    private static final byte[] MAGIC = { 'P', 'I', 'P', 'A' };
    private static final byte VERSION = 0x01;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final JsonMapper json;
    private final ImageService images;
    private final byte[] key;

    public PipaExporter(JsonMapper json, ImageService images, @Value("${pipa.export.key:}") String base64Key) {
        this.json = json;
        this.images = images;
        this.key = base64Key.isBlank() ? null : Base64.getDecoder().decode(base64Key);
        if (key != null && key.length != 32) {
            throw new IllegalStateException("PIPA_EXPORT_KEY deve ser base64 de 32 bytes (AES-256)");
        }
    }

    public byte[] export(BoardContent content) {
        return encrypt(json.writeValueAsBytes(toJson(content)));
    }

    /** Mesma estrutura de {@code _buildBoardJson} no app. */
    Map<String, Object> toJson(BoardContent content) {
        // Ids reais → ids estáveis do arquivo ("page-0", "page-1", …), como no app
        Map<UUID, String> exportIds = new HashMap<>();
        List<PageDto> pages = content.pages();
        for (int i = 0; i < pages.size(); i++) {
            exportIds.put(pages.get(i).id(), "page-" + i);
        }

        List<Map<String, Object>> pagesJson = new ArrayList<>();
        for (PageDto page : pages) {
            List<Map<String, Object>> buttonsJson = content.buttons().stream()
                    .filter(b -> b.pageId().equals(page.id()))
                    .map(b -> buttonJson(b, exportIds))
                    .toList();
            Map<String, Object> p = new LinkedHashMap<>();
            p.put("exportId", exportIds.get(page.id()));
            p.put("title", page.title());
            p.put("sortOrder", page.sortOrder());
            p.put("bgColor", page.bgColor());
            p.put("layoutRows", page.layoutRows());
            p.put("layoutCols", page.layoutCols());
            p.put("buttons", buttonsJson);
            pagesJson.add(p);
        }

        Map<String, Object> board = new LinkedHashMap<>();
        board.put("title", content.board().title());
        board.put("defaultLayoutRows", content.board().defaultLayoutRows());
        board.put("defaultLayoutCols", content.board().defaultLayoutCols());
        board.put("showActivityBar", content.board().showActivityBar());
        board.put("showSidebar", content.board().showSidebar());
        board.put("sidebarRows", content.board().sidebarRows());
        board.put("useTu", content.board().useTu());
        board.put("conjugationLongPress", content.board().conjugationLongPress());

        Map<String, Object> root = new LinkedHashMap<>();
        root.put("version", 1);
        root.put("type", "board");
        root.put("exportedAt", LocalDateTime.now().toString());
        root.put("board", board);
        root.put("pages", pagesJson);
        root.put("sidebarButtons", content.sidebarButtons().stream().map(b -> sidebarJson(b, exportIds)).toList());
        return root;
    }

    private Map<String, Object> buttonJson(ButtonDto b, Map<UUID, String> exportIds) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("row", b.gridRow());
        m.put("col", b.gridCol());
        m.put("subPageIndex", b.subPageIndex());
        m.put("textDisplay", b.textDisplay());
        m.put("textTts", b.textTts());
        putImage(m, b.imageRef());
        m.put("bgColor", b.bgColor());
        m.put("borderColor", b.borderColor());
        m.put("actionVocalize", b.actionVocalize());
        m.put("actionNavigateToPageId", navTarget(b.actionNavigateToPageId(), exportIds));
        m.put("conjugateVerb", b.conjugateVerb());
        return m;
    }

    private Map<String, Object> sidebarJson(SidebarButtonDto b, Map<UUID, String> exportIds) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("sortOrder", b.sortOrder());
        m.put("textDisplay", b.textDisplay());
        m.put("textTts", b.textTts());
        putImage(m, b.imageRef());
        m.put("bgColor", b.bgColor());
        m.put("borderColor", b.borderColor());
        m.put("actionVocalize", b.actionVocalize());
        m.put("actionNavigateToPageId", navTarget(b.actionNavigateToPageId(), exportIds));
        return m;
    }

    /** Pictograma do banco segue como referência; imagem enviada vai embutida em base64. */
    private void putImage(Map<String, Object> m, String ref) {
        boolean asset = ref != null && ref.startsWith("assets/");
        m.put("imageRef", asset ? ref : null);
        m.put("imageData", ImageService.parseRef(ref)
                .flatMap(images::contentForExport)
                .map(Base64.getEncoder()::encodeToString)
                .orElse(null));
    }

    private static String navTarget(UUID pageId, Map<UUID, String> exportIds) {
        return pageId == null ? null : exportIds.get(pageId);
    }

    private byte[] encrypt(byte[] plain) {
        if (key == null) {
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "A exportação ainda não está configurada no servidor.");
        }
        try {
            byte[] iv = new byte[16];
            RANDOM.nextBytes(iv);
            Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding"); // PKCS5 no Java = PKCS7 para AES
            cipher.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
            byte[] encrypted = cipher.doFinal(plain);
            return ByteBuffer.allocate(MAGIC.length + 1 + iv.length + encrypted.length)
                    .put(MAGIC).put(VERSION).put(iv).put(encrypted).array();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("Falha ao criptografar .pipa", e);
        }
    }
}
