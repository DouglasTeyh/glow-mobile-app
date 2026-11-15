package com.glow.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.HashSet;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class CorporateIdentityServiceTest {

    private CorporateIdentityService service;

    @BeforeEach
    void setUp() {
        service = new CorporateIdentityService();
    }

    @Test
    void testStandardFormulaFromPrompt() {
        String email = service.generateCorporateEmail(
                "Lucas Pereira",
                "27/04/2006",
                "Studio Noir Beleza",
                Set.of()
        );
        assertEquals("lucas272006.studionoirbeleza@glow.com", email);
    }

    @Test
    void testIsoDateFormat() {
        String email = service.generateCorporateEmail(
                "Lucas",
                "2006-04-27",
                "Studio Noir Beleza",
                Set.of()
        );
        assertEquals("lucas272006.studionoirbeleza@glow.com", email);
    }

    @Test
    void testCollisionAppendsNumericSuffix() {
        Set<String> existing = new HashSet<>();
        existing.add("lucas272006.studionoirbeleza@glow.com");

        String email = service.generateCorporateEmail(
                "Lucas Silva",
                "27/04/2006",
                "Studio Noir Beleza",
                existing
        );
        assertEquals("lucas272006.studionoirbeleza1@glow.com", email);
    }

    @Test
    void testAccentsAndSpecialCharactersStripped() {
        String email = service.generateCorporateEmail(
                "Élida Conceição",
                "05/11/1998",
                "Clínica Glow & Estética Avançada!",
                Set.of()
        );
        assertEquals("elida051998.clinicaglowesteticaavancada@glow.com", email);
    }
}

