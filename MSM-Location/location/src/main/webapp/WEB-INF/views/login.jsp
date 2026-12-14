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
<body class="entry">
<main class="login">
    <div class="picture"></div>
    <form method="post" action="${ctx}/login">
        <input type="hidden" name="token" value="${sessionScope.token}">
        <div class="logo">MSM <span>Location</span></div>
        <h1>Connexion</h1>
        <c:if test="${not empty error}"><p class="alert"><c:out value="${error}"/></p><c:remove var="error" scope="session"/></c:if>
        <label>Identifiant<input name="login" required autocomplete="username"></label>
        <label>Mot de passe<input name="password" type="password" required autocomplete="current-password"></label>
        <button>Se connecter</button>
    </form>
</main></body></html>
