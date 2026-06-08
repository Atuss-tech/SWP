<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO _user = (SessionUserDTO) session.getAttribute("currentUser");
    if (_user == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String _base = request.getContextPath();
    String _role = _user.getRole();
    String _name = _user.getName();
%>
<%-- +++++ SIDEBAR DATA +++++ --%>
<%
    String _currentPage = request.getAttribute("currentPage") != null
        ? (String) request.getAttribute("currentPage") : "";
    boolean _isActive = false;
%>
