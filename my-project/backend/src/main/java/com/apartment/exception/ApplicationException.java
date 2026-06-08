package com.apartment.exception;

/**
 * ApplicationException - Base exception for the application
 */
public class ApplicationException extends Exception {
    private String errorCode;
    private Object details;

    public ApplicationException(String message) {
        super(message);
        this.errorCode = "APPLICATION_ERROR";
    }

    public ApplicationException(String message, Throwable cause) {
        super(message, cause);
        this.errorCode = "APPLICATION_ERROR";
    }

    public ApplicationException(String errorCode, String message) {
        super(message);
        this.errorCode = errorCode;
    }

    public ApplicationException(String errorCode, String message, Object details) {
        super(message);
        this.errorCode = errorCode;
        this.details = details;
    }

    public String getErrorCode() { return errorCode; }
    public void setErrorCode(String errorCode) { this.errorCode = errorCode; }

    public Object getDetails() { return details; }
    public void setDetails(Object details) { this.details = details; }

    @Override
    public String toString() {
        return "ApplicationException{" +
                "errorCode='" + errorCode + '\'' +
                ", message='" + getMessage() + '\'' +
                '}';
    }
}
