<%@ include file="../header.jspf" %>
<div class="bar"><h1>Clients</h1><c:if test="${admin}"><a class="btn" href="${ctx}/clients?action=form">Ajouter un client</a></c:if></div>

<div class="scroll"><table>
<thead><tr><th>Prénom</th><th>Nom</th><th>Courriel</th><th>Téléphone</th><th>Adresse</th><th>Numéro de permis</th><th>Actions</th></tr></thead>
<tbody>
<c:forEach items="${rows}" var="r">
    <tr>
        <td><c:out value="${r.prenom}"/></td>
        <td><c:out value="${r.nom}"/></td>
        <td><c:out value="${r.email}"/></td>
        <td><c:out value="${r.telephone}"/></td>
        <td><c:out value="${r.adresse}"/></td>
        <td><c:out value="${r.permis}"/></td>
        <td><div class="actions">
        <c:if test="${admin}"><a href="${ctx}/clients?action=form&amp;id=${r.id}">Modifier</a>
            <form method="post" action="${ctx}/clients" onsubmit="return confirm('Confirmer cette action ?')">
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
