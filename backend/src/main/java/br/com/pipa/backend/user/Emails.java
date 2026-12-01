package br.com.pipa.backend.user;

import java.util.Locale;

public final class Emails {

    private Emails() {
    }

    /** Forma canônica usada para gravar e comparar e-mails. */
    public static String normalize(String email) {
        return email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }
}
