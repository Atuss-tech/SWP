package com.apartment.dto;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * ErrorResponse DTO - Standard error response format
 */
public class ErrorResponse {
    private String errorCode;
    private String message;
    private Object details;
    private String traceId;
    private LocalDateTime timestamp;

    // Constructors
    public ErrorResponse() {
        this.timestamp = LocalDateTime.now();
        this.traceId = UUID.randomUUID().toString();
    }

    public ErrorResponse(String errorCode, String message) {
        this();
        this.errorCode = errorCode;
        this.message = message;
    }

    // Factory methods
    public static ErrorResponse error(String code, String message) {
        return new ErrorResponse(code, message);
    }

    public static ErrorResponse error(String code, String message, Object details) {
        ErrorResponse response = new ErrorResponse(code, message);
        response.details = details;
        return response;
    }

    public static ErrorResponse unauthorized(String message) {
        return new ErrorResponse("UNAUTHORIZED", message);
    }

    public static ErrorResponse forbidden(String message) {
        return new ErrorResponse("FORBIDDEN", message);
    }

    public static ErrorResponse notFound(String message) {
        return new ErrorResponse("NOT_FOUND", message);
    }

    public static ErrorResponse badRequest(String message) {
        return new ErrorResponse("BAD_REQUEST", message);
    }

    public static ErrorResponse serverError(String message) {
        return new ErrorResponse("SERVER_ERROR", message);
    }

    // Getters and Setters
    public String getErrorCode() { return errorCode; }
    public void setErrorCode(String errorCode) { this.errorCode = errorCode; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Object getDetails() { return details; }
    public void setDetails(Object details) { this.details = details; }

    public String getTraceId() { return traceId; }
    public void setTraceId(String traceId) { this.traceId = traceId; }

    public LocalDateTime getTimestamp() { return timestamp; }
    public void setTimestamp(LocalDateTime timestamp) { this.timestamp = timestamp; }

    @Override
    public String toString() {
        return "ErrorResponse{" +
                "errorCode='" + errorCode + '\'' +
                ", message='" + message + '\'' +
                ", traceId='" + traceId + '\'' +
                '}';
    }
}
