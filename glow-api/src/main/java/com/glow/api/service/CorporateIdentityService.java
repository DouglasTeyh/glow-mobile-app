package com.glow.api.service;

import org.springframework.stereotype.Service;

import java.text.Normalizer;
import java.util.Set;

@Service
public class CorporateIdentityService {

    public String generateCorporateEmail(String fullName, String birthDate, String establishmentName, Set<String> existingEmails) {
        String cleanFullName = fullName != null ? fullName.trim() : "usuario";
        if (cleanFullName.isEmpty()) {
            cleanFullName = "usuario";
        }

        String firstToken = cleanFullName.split("\\s+")[0];
        String firstNameNormalized = normalizeSlug(firstToken);
        if (firstNameNormalized.isEmpty()) {
            firstNameNormalized = "user";
        }

        String day2Digits = "01";
        String year4Digits = "2000";

        if (birthDate != null && !birthDate.isBlank()) {
            String trimmedDate = birthDate.trim();
            if (trimmedDate.contains("/")) {
                String[] parts = trimmedDate.split("/");
                if (parts.length >= 3) {
                    day2Digits = String.format("%02d", parseLeadingInt(parts[0], 1));
                    year4Digits = String.format("%04d", parseLeadingInt(parts[2], 2000));
                }
            } else if (trimmedDate.contains("-")) {
                String[] parts = trimmedDate.split("-");
                if (parts.length >= 3) {
                    if (parts[0].length() == 4) {
                        year4Digits = String.format("%04d", parseLeadingInt(parts[0], 2000));
                        day2Digits = String.format("%02d", parseLeadingInt(parts[2], 1));
                    } else {
                        day2Digits = String.format("%02d", parseLeadingInt(parts[0], 1));
                        year4Digits = String.format("%04d", parseLeadingInt(parts[2], 2000));
                    }
                }
            }
        }

        String establishmentSlug = normalizeSlug(establishmentName);
        if (establishmentSlug.isEmpty()) {
            establishmentSlug = "glowsalon";
        }

        String basePrefix = firstNameNormalized + day2Digits + year4Digits + "." + establishmentSlug;
        String candidate = basePrefix + "@glow.com";

        if (existingEmails == null || !existingEmails.contains(candidate.toLowerCase())) {
            return candidate.toLowerCase();
        }

        int suffix = 1;
        while (existingEmails.contains((basePrefix + suffix + "@glow.com").toLowerCase())) {
            suffix++;
        }
        return (basePrefix + suffix + "@glow.com").toLowerCase();
    }

    public String normalizeSlug(String input) {
        if (input == null) return "";
        String normalized = Normalizer.normalize(input, Normalizer.Form.NFD);
        return normalized.replaceAll("[^\\p{ASCII}]", "")
                .toLowerCase()
                .replaceAll("[^a-z0-9]", "");
    }

    private int parseLeadingInt(String val, int fallback) {
        try {
            String digits = val.replaceAll("[^0-9]", "");
            return digits.isEmpty() ? fallback : Integer.parseInt(digits);
        } catch (Exception e) {
            return fallback;
        }
    }
}

