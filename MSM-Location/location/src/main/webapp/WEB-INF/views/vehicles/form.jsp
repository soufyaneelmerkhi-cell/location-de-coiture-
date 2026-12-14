<%@ include file="../header.jspf" %>
<a href="${ctx}/vehicles">← Véhicules</a>
<h1>${empty item ? 'Ajouter' : 'Modifier'} un véhicule</h1>

<form class="panel" method="post" action="${ctx}/vehicles">
    <input type="hidden" name="token" value="${sessionScope.token}">
    <input type="hidden" name="id" value="${item.id}">
<label>Immatriculation
    <input type="text" name="immatriculation" required value='<c:out value="${item.immatriculation}"/>'></label>
<label>Marque
    <input type="text" name="marque" required value='<c:out value="${item.marque}"/>'></label>
<label>Modèle
    <input type="text" name="modele" required value='<c:out value="${item.modele}"/>'></label>
<label>Année
    <input type="number" name="annee" required value='<c:out value="${item.annee}"/>'></label>
<label>Catégorie
    <select name="categorie_id" required>
        <option value="">Choisir</option>
        <c:forEach items="${categories}" var="opt">
            <option value="${opt.id}" ${item.categorie_id eq opt.id ? 'selected' : ''}><c:out value="${opt.libelle}"/></option>
        </c:forEach>
    </select></label>
<label>État
    <select name="statut">
        <option value="DISPONIBLE" ${item.statut eq 'DISPONIBLE' ? 'selected' : ''}>DISPONIBLE</option>
        <option value="MAINTENANCE" ${item.statut eq 'MAINTENANCE' ? 'selected' : ''}>MAINTENANCE</option>
    </select></label>
    <button name="action" value="save">Enregistrer</button>
</form>
<%@ include file="../footer.jspf" %>
