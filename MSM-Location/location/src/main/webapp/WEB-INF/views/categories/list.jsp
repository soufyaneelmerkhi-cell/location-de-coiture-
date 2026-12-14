<%@ include file="../header.jspf" %>
<div class="bar"><h1>Catégories</h1><c:if test="${admin}"><a class="btn" href="${ctx}/categories?action=form">Ajouter une catégorie</a></c:if></div>

<div class="scroll"><table>
<thead><tr><th>Libellé</th><th>Tarif par jour (DH)</th><th>Actions</th></tr></thead>
<tbody>
<c:forEach items="${rows}" var="r">
    <tr>
        <td><c:out value="${r.libelle}"/></td>
        <td><c:out value="${r.tarif}"/></td>
        <td><div class="actions">
        <c:if test="${admin}"><a href="${ctx}/categories?action=form&amp;id=${r.id}">Modifier</a>
            <form method="post" action="${ctx}/categories" onsubmit="return confirm('Confirmer cette action ?')">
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
