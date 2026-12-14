<%@ include file="../header.jspf" %>
<a href="${ctx}/users">← Comptes</a>
<h1>${empty item ? 'Ajouter' : 'Modifier'} un compte</h1>

<form class="panel" method="post" action="${ctx}/users">
    <input type="hidden" name="token" value="${sessionScope.token}">
    <input type="hidden" name="id" value="${item.id}">
<label>Identifiant
    <input type="text" name="login" required value='<c:out value="${item.login}"/>'></label>
<label>Mot de passe (8 caractères minimum, laisser vide pour conserver l’ancien)
    <input type="password" name="password" minlength="8" ${empty item ? "required" : ""}></label>
<label>Rôle
    <select name="role">
        <option value="CLIENT" ${item.role eq 'CLIENT' ? 'selected' : ''}>CLIENT</option>
        <option value="ADMIN" ${item.role eq 'ADMIN' ? 'selected' : ''}>ADMIN</option>
    </select></label>
<label>Client
    <select name="client_id" >
        <option value="">Aucun (administrateur)</option>
        <c:forEach items="${clients}" var="opt">
            <option value="${opt.id}" ${item.client_id eq opt.id ? 'selected' : ''}><c:out value="${opt.libelle}"/></option>
        </c:forEach>
    </select></label>
    <button name="action" value="save">Enregistrer</button>
</form>
<%@ include file="../footer.jspf" %>
