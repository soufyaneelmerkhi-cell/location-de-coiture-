<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MSM Location</title>
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
</head>
<body><main><h1>Erreur <c:out value="${requestScope['jakarta.servlet.error.status_code']}" default="500"/></h1>
<c:out value="${error}" default="Cette page est indisponible ou son accès est limité."/>
<p><a href="${ctx}/login">Revenir à la connexion</a></p></main></body></html>
