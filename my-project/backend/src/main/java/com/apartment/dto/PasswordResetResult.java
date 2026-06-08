package com.apartment.dto;

public class PasswordResetResult {
    private boolean success;
    private String errorCode;
    private String message;
    private String resetToken;

    public static PasswordResetResult success(String message) {
        PasswordResetResult result = new PasswordResetResult();
        result.success = true;
        result.message = message;
        return result;
    }

    public static PasswordResetResult successWithToken(String message, String resetToken) {
        PasswordResetResult result = success(message);
        result.resetToken = resetToken;
        return result;
    }

    public static PasswordResetResult error(String errorCode, String message) {
        PasswordResetResult result = new PasswordResetResult();
        result.success = false;
        result.errorCode = errorCode;
        result.message = message;
        return result;
    }

    public boolean isSuccess() { return success; }
    public void setSuccess(boolean success) { this.success = success; }
    public String getErrorCode() { return errorCode; }
    public void setErrorCode(String errorCode) { this.errorCode = errorCode; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public String getResetToken() { return resetToken; }
    public void setResetToken(String resetToken) { this.resetToken = resetToken; }
}
