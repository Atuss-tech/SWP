package com.apartment.util;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonSyntaxException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.logging.Logger;

/**
 * JsonUtil - JSON serialization and deserialization utilities
 */
public class JsonUtil {
    private static final Logger logger = Logger.getLogger(JsonUtil.class.getName());

    private static final Gson gson = new GsonBuilder()
        .registerTypeAdapter(LocalDateTime.class, (com.google.gson.JsonSerializer<LocalDateTime>)
            (src, typeOfSrc, context) -> src == null ? null : context.serialize(src.format(DateTimeFormatter.ISO_LOCAL_DATE_TIME)))
        .registerTypeAdapter(LocalDateTime.class, (com.google.gson.JsonDeserializer<LocalDateTime>)
            (json, typeOfT, context) -> json == null ? null : LocalDateTime.parse(json.getAsString(), DateTimeFormatter.ISO_LOCAL_DATE_TIME))
        .setPrettyPrinting()
        .serializeNulls()
        .create();

    /**
     * Serialize an object to JSON string
     */
    public static String toJson(Object obj) {
        if (obj == null) {
            return null;
        }
        try {
            return gson.toJson(obj);
        } catch (Exception e) {
            logger.warning("Error serializing object to JSON: " + e.getMessage());
            return null;
        }
    }

    /**
     * Deserialize a JSON string to an object
     */
    public static <T> T fromJson(String json, Class<T> classOfT) {
        if (json == null || json.isEmpty()) {
            return null;
        }
        try {
            return gson.fromJson(json, classOfT);
        } catch (JsonSyntaxException e) {
            logger.warning("Error deserializing JSON: " + e.getMessage());
            return null;
        }
    }

    /**
     * Pretty print JSON string
     */
    public static String prettyPrint(String json) {
        if (json == null) {
            return null;
        }
        try {
            Object obj = gson.fromJson(json, Object.class);
            return gson.toJson(obj);
        } catch (Exception e) {
            return json; // Return original if parsing fails
        }
    }

    /**
     * Check if a string is valid JSON
     */
    public static boolean isValidJson(String json) {
        try {
            gson.fromJson(json, Object.class);
            return true;
        } catch (JsonSyntaxException e) {
            return false;
        }
    }
}
