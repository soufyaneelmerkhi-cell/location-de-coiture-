<%@ include file="../header.jspf" %>
<div class="bar"><h1>Véhicules</h1><c:if test="${admin}"><a class="btn" href="${ctx}/vehicles?action=form">Ajouter un véhicule</a></c:if></div>
<form class="search" method="get" action="${ctx}/vehicles">
    <input name="marque" placeholder="Marque, modèle ou plaque" value='<c:out value="${param.marque}"/>'>
    <select name="categorieId"><option value="">Toutes les catégories</option>
        <c:forEach items="${categories}" var="cat"><option value="${cat.id}" ${param.categorieId eq cat.id ? 'selected' : ''}><c:out value="${cat.libelle}"/></option></c:forEach>
    </select>
    <button>Rechercher</button>
</form>
<p>La disponibilité aux dates choisies est vérifiée à la réservation.</p>
<div class="scroll"><table>
<thead><tr><th>Illustration</th><th>Immatriculation</th><th>Marque</th><th>Modèle</th><th>Année</th><th>Catégorie</th><th>État</th><th>DH / jour</th><th>Actions</th></tr></thead>
<tbody>
<c:forEach items="${rows}" var="r">
    <tr>
        <td><img src="${ctx}/assets/Images/${empty r.photo ? 'auto.png' : r.photo}" alt=""></td>
        <td><c:out value="${r.immatriculation}"/></td>
        <td><c:out value="${r.marque}"/></td>
        <td><c:out value="${r.modele}"/></td>
        <td><c:out value="${r.annee}"/></td>
        <td><c:out value="${r.libelle}"/></td>
        <td><c:out value="${r.statut}"/></td>
        <td><c:out value="${r.tarif}"/></td>
        <td><div class="actions">
        <c:if test="${admin}"><a href="${ctx}/vehicles?action=form&amp;id=${r.id}">Modifier</a>
            <form method="post" action="${ctx}/vehicles" onsubmit="return confirm('Confirmer cette action ?')">
                <input type="hidden" name="token" value="${sessionScope.token}">
                <input type="hidden" name="id" value="${r.id}">
                <button class="danger" name="action" value="delete">Supprimer</button>
            </form></c:if>
        <c:if test="${not admin and r.statut eq 'DISPONIBLE'}"><a href="${ctx}/rentals?action=form&amp;vehicle=${r.id}">Réserver</a></c:if>
        </div></td>
    </tr>
</c:forEach>
</tbody></table></div>
<c:if test="${empty rows}"><p>Aucun résultat pour le moment.</p></c:if>
<%@ include file="../footer.jspf" %>

