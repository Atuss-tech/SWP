package com.apartment.exception;

/**
 * ResourceNotFoundException - Thrown when a resource is not found
 */
public class ResourceNotFoundException extends ApplicationException {
    public ResourceNotFoundException(String resourceType, Object id) {
        super("NOT_FOUND", resourceType + " not found with id: " + id);
    }

    public ResourceNotFoundException(String message) {
        super("NOT_FOUND", message);
    }
}

/**
 * ValidationException - Thrown when validation fails
 */
class ValidationException extends ApplicationException {
    public ValidationException(String message) {
        super("VALIDATION_ERROR", message);
    }

    public ValidationException(String message, Object details) {
        super("VALIDATION_ERROR", message, details);
    }
}

/**
 * DuplicateResourceException - Thrown when resource already exists
 */
class DuplicateResourceException extends ApplicationException {
    public DuplicateResourceException(String message) {
        super("DUPLICATE_RESOURCE", message);
    }
}

/**
 * UnauthorizedException - Thrown when user is not authorized
 */
class UnauthorizedException extends ApplicationException {
    public UnauthorizedException(String message) {
        super("UNAUTHORIZED", message);
    }
}
