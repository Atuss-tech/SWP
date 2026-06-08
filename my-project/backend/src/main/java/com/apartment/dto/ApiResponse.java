package com.apartment.dto;

import java.util.HashMap;
import java.util.Map;

public class ApiResponse {
    private boolean success;
    private Object data;
    private Map<String, Object> error;
    private Map<String, Object> meta;
    private String message;

    public ApiResponse() {}

    public static ApiResponse success(Object data) {
        ApiResponse response = new ApiResponse();
        response.success = true;
        response.data = data;
        response.error = null;
        response.meta = new HashMap<>();
        return response;
    }

    public static ApiResponse message(String message) {
        ApiResponse response = success(null);
        response.message = message;
        return response;
    }

    public static ApiResponse error(String code, String message) {
        ApiResponse response = new ApiResponse();
        response.success = false;
        response.data = null;
        response.error = new HashMap<>();
        response.error.put("code", code);
        response.error.put("message", message);
        response.meta = new HashMap<>();
        response.message = message;
        return response;
    }

    public boolean isSuccess() { return success; }
    public void setSuccess(boolean success) { this.success = success; }
    public Object getData() { return data; }
    public void setData(Object data) { this.data = data; }
    public Map<String, Object> getError() { return error; }
    public void setError(Map<String, Object> error) { this.error = error; }
    public Map<String, Object> getMeta() { return meta; }
    public void setMeta(Map<String, Object> meta) { this.meta = meta; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
}
