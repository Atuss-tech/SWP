package com.apartment.servlet;

import com.apartment.dto.PasswordResetResult;
import com.apartment.service.ResetPasswordService;
import com.apartment.util.RequestUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.logging.Logger;

@WebServlet(name = "ResetPasswordServlet", urlPatterns = {"/reset-password"})
public class ResetPasswordServlet extends HttpServlet {
    private static final Logger logger = Logger.getLogger(ResetPasswordServlet.class.getName());
    private ResetPasswordService service;

    @Override
    public void init() {
        service = new ResetPasswordService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String token = request.getParameter("token");
        PasswordResetResult result = service.validateToken(token);
        if (result.isSuccess()) {
            request.setAttribute("token", token);
            request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
            return;
        }
        request.setAttribute("error_code", result.getErrorCode());
        request.setAttribute("message", result.getMessage());
        request.getRequestDispatcher("/reset-password-invalid.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        PasswordResetResult result = service.reset(
                request.getParameter("reset_token"),
                request.getParameter("new_password"),
                request.getParameter("confirm_password"),
                RequestUtil.getClientIp(request),
                RequestUtil.getUserAgent(request));

        if (result.isSuccess()) {
            request.setAttribute("message", result.getMessage());
            request.getRequestDispatcher("/reset-password-success.jsp").forward(request, response);
            return;
        }
        logger.info("Reset password rejected with code: " + result.getErrorCode());
        request.setAttribute("token", request.getParameter("reset_token"));
        request.setAttribute("error_code", result.getErrorCode());
        request.setAttribute("message", result.getMessage());
        request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
    }
}
