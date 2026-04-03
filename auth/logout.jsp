<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    try {
        session.invalidate();
    } catch (Exception e) {}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Logout</title>
</head>
<body>
    <p>Logging out... <a href="../home.jsp">Click here if not redirected</a></p>
    <script>window.location.href='../home.jsp';</script>
</body>
</html>
