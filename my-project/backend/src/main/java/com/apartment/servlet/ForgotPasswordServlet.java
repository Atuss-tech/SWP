package com.apartment.servlet;

import com.apartment.dto.PasswordResetResult;
import com.apartment.service.ForgotPasswordService;
import com.apartment.util.RequestUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.logging.Logger;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password", "/resend-reset"})
public class ForgotPasswordServlet extends HttpServlet {
    private static final Logger logger = Logger.getLogger(ForgotPasswordServlet.class.getName());
    private ForgotPasswordService service;

    @Override
    public void init() {
        service = new ForgotPasswordService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String identifier = request.getParameter("email_or_phone");
        String channel = request.getParameter("channel");
        PasswordResetResult result = service.requestReset(identifier, channel, RequestUtil.getClientIp(request), RequestUtil.getUserAgent(request));
        if (result.isSuccess()) {
            request.setAttribute("message", result.getMessage());
            if (result.getResetToken() != null) {
                request.setAttribute("resetLink", request.getContextPath() + "/reset-password?token=" + result.getResetToken());
            }
            request.getRequestDispatcher("/forgot-password-result.jsp").forward(request, response);
            return;
        }
        if ("RESET_RATE_LIMIT".equals(result.getErrorCode())) {
            response.setStatus(429);
        } else {
            response.setStatus(400);
        }
        logger.info("Forgot password rejected with code: " + result.getErrorCode());
        request.setAttribute("error_code", result.getErrorCode());
        request.setAttribute("message", result.getMessage());
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }
}
