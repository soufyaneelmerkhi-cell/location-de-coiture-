<%@ include file="header.jspf" %>
<div class="bar"><h1>Tableau de bord</h1><a class="btn" href="${ctx}/rentals?action=form">Ajouter une location</a></div>
<div class="stats">
    <div>Locations<b>${stats.total}</b></div>
    <div>Réservées ou en cours<b>${stats.actives}</b></div>
    <div>${admin ? 'Recettes' : 'Dépenses'} des locations terminées<b>${stats.revenu} DH</b></div>
</div>
<h2>Dernières locations</h2>
<div class="scroll"><table>
<thead><tr><th>Client</th><th>Véhicule</th><th>Premier jour</th><th>Dernier jour</th><th>État</th><th>Total (DH)</th><th>Actions</th></tr></thead>
<tbody>
<c:forEach items="${rows}" var="r">
    <tr>
        <td><c:out value="${r.client}"/></td>
        <td><c:out value="${r.vehicule}"/></td>
        <td><c:out value="${r.debut}"/></td>
        <td><c:out value="${r.fin}"/></td>
        <td><c:out value="${r.statut}"/></td>
        <td><c:out value="${r.montant}"/></td>
        <td><div class="actions">
        <c:if test="${admin}"><a href="${ctx}/rentals?action=form&amp;id=${r.id}">Modifier</a>
            <form method="post" action="${ctx}/rentals" onsubmit="return confirm('Confirmer cette action ?')">
                <input type="hidden" name="token" value="${sessionScope.token}">
                <input type="hidden" name="id" value="${r.id}">
                <button class="danger" name="action" value="delete">Supprimer</button>
            </form></c:if>
        <c:if test="${r.statut eq 'RESERVEE'}"><form method="post" action="${ctx}/rentals" onsubmit="return confirm('Confirmer cette action ?')">
                <input type="hidden" name="token" value="${sessionScope.token}">
                <input type="hidden" name="id" value="${r.id}">
                <button class="danger" name="action" value="cancel">Annuler</button>
            </form></c:if>
        </div></td>
    </tr>
</c:forEach>
</tbody></table></div>
<c:if test="${empty rows}"><p>Aucun résultat pour le moment.</p></c:if>
<p><a href="${ctx}/rentals">Voir toutes les locations →</a></p>
<%@ include file="footer.jspf" %>
