<%@ include file="../header.jspf" %>
<div class="bar"><h1>Comptes</h1><c:if test="${admin}"><a class="btn" href="${ctx}/users?action=form">Ajouter un compte</a></c:if></div>

<div class="scroll"><table>
<thead><tr><th>Identifiant</th><th>Rôle</th><th>Client</th><th>Actions</th></tr></thead>
<tbody>
<c:forEach items="${rows}" var="r">
    <tr>
        <td><c:out value="${r.login}"/></td>
        <td><c:out value="${r.role}"/></td>
        <td><c:out value="${r.client}"/></td>
        <td><div class="actions">
        <c:if test="${admin}"><a href="${ctx}/users?action=form&amp;id=${r.id}">Modifier</a>
            <form method="post" action="${ctx}/users" onsubmit="return confirm('Confirmer cette action ?')">
                <input type="hidden" name="token" value="${sessionScope.token}">
                <input type="hidden" name="id" value="${r.id}">
                <button class="danger" name="action" value="delete">Supprimer</button>
            </form></c:if>
        
        </div></td>
    </tr>
</c:forEach>
</tbody></table></div>
<c:if test="${empty rows}"><p>Aucun résultat pour le moment.</p></c:if>
<%@ include file="../footer.jspf" %>
