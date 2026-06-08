package com.apartment.exception;

/**
 * AuthenticationException - Thrown when authentication fails
 */
public class AuthenticationException extends ApplicationException {
    public AuthenticationException(String message) {
        super("AUTHENTICATION_FAILED", message);
    }

    public AuthenticationException(String message, Throwable cause) {
        super("AUTHENTICATION_FAILED", message);
        initCause(cause);
    }
}
