<%@ include file="../header.jspf" %>
<a href="${ctx}/categories">← Catégories</a>
<h1>${empty item ? 'Ajouter' : 'Modifier'} une catégorie</h1>

<form class="panel" method="post" action="${ctx}/categories">
    <input type="hidden" name="token" value="${sessionScope.token}">
    <input type="hidden" name="id" value="${item.id}">
<label>Libellé
    <input type="text" name="libelle" required value='<c:out value="${item.libelle}"/>'></label>
<label>Tarif par jour (DH)
    <input type="number" name="tarif" required value='<c:out value="${item.tarif}"/>' step="0.01" min="0.01"></label>
    <button name="action" value="save">Enregistrer</button>
</form>
<%@ include file="../footer.jspf" %>
