package com.apartment.filter;

import com.apartment.dto.ErrorResponse;
import com.apartment.util.JsonUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.logging.Logger;

/**
 * AuthenticationFilter - Validate user authentication before accessing protected resources
 */
@WebFilter(filterName = "AuthenticationFilter",
        urlPatterns = {"/api/v1/admin/*", "/admin/*"},
        dispatcherTypes = {DispatcherType.REQUEST})
public class AuthenticationFilter implements Filter {
    private static final Logger logger = Logger.getLogger(AuthenticationFilter.class.getName());

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        try {
            // Get session (don't create if not exists)
            HttpSession session = httpRequest.getSession(false);

            // Check if session exists and user is authenticated
            if (session == null || session.getAttribute("currentUser") == null) {
                handleUnauthorized(httpResponse, httpRequest);
                return;
            }

            // Check if 2FA is pending and hasn't expired
            Boolean pending2FA = (Boolean) session.getAttribute("pending2FA");
            if (pending2FA != null && pending2FA) {
                Long twoFAExpiry = (Long) session.getAttribute("twoFAExpiry");
                if (twoFAExpiry != null && System.currentTimeMillis() > twoFAExpiry) {
                    session.invalidate();
                    ErrorResponse error = ErrorResponse.error("2FA_SESSION_EXPIRED", "2FA verification session expired");
                    sendErrorResponse(httpResponse, HttpServletResponse.SC_UNAUTHORIZED, error);
                    return;
                }
            }

            // Continue to next filter/servlet
            chain.doFilter(request, response);

        } catch (Exception e) {
            logger.severe("Authentication filter error: " + e.getMessage());
            sendErrorResponse(httpResponse, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    ErrorResponse.serverError("Internal server error"));
        }
    }

    private void handleUnauthorized(HttpServletResponse response, HttpServletRequest request)
            throws IOException {
        String servletPath = request.getServletPath();

        if (servletPath.startsWith("/api/")) {
            // Return JSON error for API requests
            ErrorResponse error = ErrorResponse.unauthorized("Authentication required");
            sendErrorResponse(response, HttpServletResponse.SC_UNAUTHORIZED, error);
        } else {
            // Redirect to login page for web requests
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }

    private void sendErrorResponse(HttpServletResponse response, int statusCode, ErrorResponse error)
            throws IOException {
        response.setStatus(statusCode);
        response.setContentType("application/json;charset=UTF-8");

        try (PrintWriter out = response.getWriter()) {
            String json = JsonUtil.toJson(error);
            out.print(json);
            out.flush();
        }
    }

    @Override
    public void init(FilterConfig config) throws ServletException {
        logger.info("AuthenticationFilter initialized");
    }

    @Override
    public void destroy() {
        logger.info("AuthenticationFilter destroyed");
    }
}
