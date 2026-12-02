package com.glow.api.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.glow.api.dto.booking.BookingDTO;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.io.File;
import java.nio.file.AtomicMoveNotSupportedException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class DataPersistenceService {

    private static final Logger log = LoggerFactory.getLogger(DataPersistenceService.class);

    private final ObjectMapper objectMapper = new ObjectMapper();
    private final File dataFile;

    public record UserRecord(
            String userId,
            String fullName,
            String email,
            String cpfCnpj,
            String phone,
            String password,
            String role,
            String establishmentId,
            String employeeId,
            boolean mustChangePassword,
            String token
    ) {
        public UserRecord withPassword(String newPassword, boolean newMustChange) {
            return new UserRecord(
                    userId, fullName, email, cpfCnpj, phone, newPassword, role,
                    establishmentId, employeeId, newMustChange, token
            );
        }
    }

    private final Map<String, UserRecord> users = new ConcurrentHashMap<>();
    private final Map<String, EstablishmentOnboardingWizardResponse> establishments = new ConcurrentHashMap<>();
    private final Map<String, BookingDTO> bookings = new ConcurrentHashMap<>();
    private volatile Map<String, Object> ledgerSection = new HashMap<>();

    public DataPersistenceService() {
        this(defaultDataFile());
    }

    private static File defaultDataFile() {
        String configured = System.getenv("GLOW_DATA_FILE");
        if (configured != null && !configured.isBlank()) {
            return new File(configured.trim());
        }
        return new File("./data/glow_live_db.json");
    }

    public DataPersistenceService(File customDataFile) {
        this.dataFile = customDataFile;
        load();
    }

    public synchronized void saveUser(UserRecord user) {
        users.put(user.email().toLowerCase(), user);
        flush();
    }

    public UserRecord findUserByEmail(String email) {
        if (email == null) return null;
        return users.get(email.trim().toLowerCase());
    }

    public UserRecord findUserByCpf(String cpf) {
        if (cpf == null) return null;
        return users.values().stream()
                .filter(u -> cpf.equals(u.cpfCnpj()))
                .findFirst()
                .orElse(null);
    }

    public synchronized void saveEstablishment(EstablishmentOnboardingWizardResponse est) {
        establishments.put(est.establishmentId(), est);
        flush();
    }

    public EstablishmentOnboardingWizardResponse getEstablishment(String id) {
        return establishments.get(id);
    }

    public List<EstablishmentOnboardingWizardResponse> getAllEstablishments() {
        return new ArrayList<>(establishments.values());
    }

    public synchronized void saveBooking(BookingDTO booking) {
        bookings.put(booking.id(), booking);
        flush();
    }

    public BookingDTO getBooking(String id) {
        return bookings.get(id);
    }

    public List<BookingDTO> getAllBookings() {
        return new ArrayList<>(bookings.values());
    }

    /** Snapshot of the financial ledger (employees, requests, totals). */
    public synchronized void saveLedgerSection(Map<String, Object> ledger) {
        this.ledgerSection = ledger == null ? new HashMap<>() : new HashMap<>(ledger);
        flush();
    }

    public Map<String, Object> getLedgerSection() {
        return ledgerSection;
    }

    public Map<String, Object> toMap(Object value) {
        return objectMapper.convertValue(value, new TypeReference<Map<String, Object>>() {});
    }

    public <T> T fromMap(Map<String, Object> map, Class<T> type) {
        return objectMapper.convertValue(map, type);
    }

    private synchronized void flush() {
        Path target = dataFile.toPath().toAbsolutePath();
        Path temp = null;
        try {
            Path parent = target.getParent();
            if (parent != null) {
                Files.createDirectories(parent);
            }
            temp = Files.createTempFile(
                    parent != null ? parent : Path.of("."),
                    "glow_live_db",
                    ".json.tmp");

            Map<String, Object> root = new HashMap<>();
            root.put("users", users);
            root.put("establishments", establishments);
            root.put("bookings", bookings);
            root.put("ledger", ledgerSection);
            objectMapper
                    .writerWithDefaultPrettyPrinter()
                    .writeValue(temp.toFile(), root);

            try {
                Files.move(temp, target,
                        StandardCopyOption.REPLACE_EXISTING,
                        StandardCopyOption.ATOMIC_MOVE);
            } catch (AtomicMoveNotSupportedException notAtomic) {
                Files.move(temp, target, StandardCopyOption.REPLACE_EXISTING);
            }
            temp = null;
        } catch (Exception e) {
            log.error("Failed to persist GLOW data to {}: {}", target, e.getMessage(), e);
        } finally {
            if (temp != null) {
                try {
                    Files.deleteIfExists(temp);
                } catch (Exception ignored) {
                    // best effort cleanup
                }
            }
        }
    }

    private synchronized void load() {
        try {
            if (dataFile.exists()) {
                Map<String, Object> root = objectMapper.readValue(dataFile, new TypeReference<>() {});
                if (root.containsKey("users")) {
                    Map<String, Object> uMap = (Map<String, Object>) root.get("users");
                    for (Map.Entry<String, Object> entry : uMap.entrySet()) {
                        UserRecord u = objectMapper.convertValue(entry.getValue(), UserRecord.class);
                        users.put(entry.getKey(), u);
                    }
                }
                if (root.containsKey("establishments")) {
                    Map<String, Object> eMap = (Map<String, Object>) root.get("establishments");
                    for (Map.Entry<String, Object> entry : eMap.entrySet()) {
                        EstablishmentOnboardingWizardResponse e = objectMapper.convertValue(entry.getValue(), EstablishmentOnboardingWizardResponse.class);
                        establishments.put(entry.getKey(), e);
                    }
                }
                if (root.containsKey("bookings")) {
                    Map<String, Object> bMap = (Map<String, Object>) root.get("bookings");
                    for (Map.Entry<String, Object> entry : bMap.entrySet()) {
                        BookingDTO b = objectMapper.convertValue(entry.getValue(), BookingDTO.class);
                        bookings.put(entry.getKey(), b);
                    }
                }
                if (root.containsKey("ledger") && root.get("ledger") instanceof Map<?, ?> lMap) {
                    Map<String, Object> ledger = new HashMap<>();
                    for (Map.Entry<?, ?> e : lMap.entrySet()) {
                        ledger.put(String.valueOf(e.getKey()), e.getValue());
                    }
                    ledgerSection = ledger;
                }
                log.info("Loaded GLOW data from {} ({} users, {} establishments, {} bookings)",
                        dataFile.getAbsolutePath(), users.size(), establishments.size(), bookings.size());
            } else {
                log.warn("No GLOW data file at {} — starting empty. Seed it before the demo.",
                        dataFile.getAbsolutePath());
            }
        } catch (Exception e) {
            log.error("Failed to load GLOW data from {}: {}", dataFile.getAbsolutePath(), e.getMessage(), e);
        }
    }
}
