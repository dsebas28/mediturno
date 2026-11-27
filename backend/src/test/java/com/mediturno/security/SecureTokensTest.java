package com.mediturno.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.HashSet;
import java.util.Set;
import org.junit.jupiter.api.Test;

class SecureTokensTest {

    @Test
    void opaqueTokensAreLongAndUnique() {
        Set<String> tokens = new HashSet<>();
        for (int i = 0; i < 1_000; i++) {
            tokens.add(SecureTokens.opaqueToken());
        }
        assertThat(tokens).hasSize(1_000);
        assertThat(tokens.iterator().next()).hasSize(43).matches("[A-Za-z0-9_-]+");
    }

    @Test
    void resetCodeIsReadableAndAvoidsAmbiguousCharacters() {
        for (int i = 0; i < 200; i++) {
            assertThat(SecureTokens.resetCode()).matches("[0-9A-HJKMNP-TV-Z]{5}-[0-9A-HJKMNP-TV-Z]{5}");
        }
    }

    @Test
    void codeNormalizationIgnoresCaseSpacesAndDashes() {
        assertThat(SecureTokens.normalizeCode(" 7kq2m - 9xh4p ")).isEqualTo("7KQ2M9XH4P");
        assertThat(SecureTokens.sha256(SecureTokens.normalizeCode("7kq2m-9xh4p")))
                .isEqualTo(SecureTokens.sha256(SecureTokens.normalizeCode("7KQ2M9XH4P")));
    }

    @Test
    void sha256IsHex64() {
        assertThat(SecureTokens.sha256("abc"))
                .isEqualTo("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
    }
}
