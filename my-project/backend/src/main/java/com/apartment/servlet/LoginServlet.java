package com.apartment.servlet;

import com.apartment.dao.AccountDAO;
import com.apartment.dto.SessionUserDTO;
import com.apartment.entity.User;
import com.apartment.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * LoginServlet - Handles user login.
 * GET  /login  -> Show login form
 * POST /login  -> Process login credentials
 *
 * Follows Post-Redirect-Get (PRG) pattern:
 * - POST: validate -> redirect to dashboard on success, forward back on error
 * - GET:  show form (or redirect if already logged in)
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private static final Logger logger = Logger.getLogger(LoginServlet.class.getName());
    private static final int MAX_FAILED_ATTEMPTS = 5;
    private static final int LOCKOUT_MINUTES = 15;

    private AccountDAO accountDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        accountDAO = new AccountDAO();
    }

    /**
     * GET /login - Display login form.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");
            String dashboardUrl = getDashboardUrl(currentUser.getRole());
            response.sendRedirect(request.getContextPath() + dashboardUrl);
            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
               .forward(request, response);
    }

    /**
     * POST /login - Process login credentials.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String identifier = request.getParameter("identifier");
        String password = request.getParameter("password");

        if (identifier == null || identifier.trim().isEmpty()
                || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Vui long nhap email/so dien thoai va mat khau.");
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                   .forward(request, response);
            return;
        }

        String clientIp = request.getRemoteAddr();

        try {
            User user = accountDAO.findByIdentifier(identifier.trim());

            if (user == null) {
                request.setAttribute("errorMessage", "Email/so dien thoai hoac mat khau khong dung.");
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                       .forward(request, response);
                return;
            }

            if (user.isAccountLocked()) {
                request.setAttribute("errorMessage",
                        "Tai khoan dang bi khoa. Vui long thu lai sau 15 phut.");
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                       .forward(request, response);
                return;
            }

            if (!"ACTIVE".equals(user.getStatus())) {
                request.setAttribute("errorMessage",
                        "Tai khoan chua duoc kich hoat hoac da bi vo hieu hoa.");
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                       .forward(request, response);
                return;
            }

            boolean passwordMatches = PasswordUtil.verifyPassword(password, user.getPasswordHash());

            if (!passwordMatches) {
                handleFailedLogin(user);
                request.setAttribute("errorMessage", "Email/so dien thoai hoac mat khau khong dung.");
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                       .forward(request, response);
                return;
            }

            recordLoginSuccess(user, clientIp);

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = request.getSession(true);
            newSession.setMaxInactiveInterval(30 * 60);

            SessionUserDTO sessionUser = new SessionUserDTO(
                user.getId(),
                user.getEmail(),
                user.getFullName(),
                user.getRole()
            );
            newSession.setAttribute("currentUser", sessionUser);

            logger.info("Dang nhap thanh cong: " + user.getEmail() + " (role=" + user.getRole() + ")");

            String dashboardUrl = getDashboardUrl(user.getRole());
            response.sendRedirect(request.getContextPath() + dashboardUrl);

        } catch (Exception e) {
            logger.log(Level.SEVERE, "Loi he thong trong qua trinh dang nhap", e);
            request.setAttribute("errorMessage", "Loi he thong. Vui long thu lai sau.");
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                   .forward(request, response);
        }
    }

    private void handleFailedLogin(User user) {
        try {
            int attempts = user.getFailedLoginAttempts() + 1;
            accountDAO.updateFailedLoginAttempts(user.getId(), attempts);
            if (attempts >= MAX_FAILED_ATTEMPTS) {
                LocalDateTime lockUntil = LocalDateTime.now().plusMinutes(LOCKOUT_MINUTES);
                accountDAO.lockAccount(user.getId(), lockUntil);
                logger.warning("Tai khoan da bi khoa: " + user.getEmail());
            }
        } catch (Exception e) {
            logger.warning("Loi cap nhat so lan dang nhap that bai: " + e.getMessage());
        }
    }

    private void recordLoginSuccess(User user, String clientIp) {
        try {
            accountDAO.recordLoginSuccess(user.getId(), clientIp);
        } catch (Exception e) {
            logger.warning("Loi ghi nhan dang nhap thanh cong: " + e.getMessage());
        }
    }

    private String getDashboardUrl(String role) {
        if (role == null) return "/admin/dashboard.jsp";
        switch (role) {
            case "ADMIN":        return "/admin/dashboard.jsp";
            case "MANAGEMENT":   return "/admin/dashboard.jsp";
            case "FINANCE":      return "/admin/dashboard.jsp";
            case "TECHNICIAN":    return "/admin/dashboard.jsp";
            case "GUARD":        return "/admin/dashboard.jsp";
            case "RESIDENT":     return "/admin/dashboard.jsp";
            default:             return "/admin/dashboard.jsp";
        }
    }
}
