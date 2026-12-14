<%@ include file="../header.jspf" %>
<a href="${ctx}/clients">← Clients</a>
<h1>${empty item ? 'Ajouter' : 'Modifier'} un client</h1>

<form class="panel" method="post" action="${ctx}/clients">
    <input type="hidden" name="token" value="${sessionScope.token}">
    <input type="hidden" name="id" value="${item.id}">
<label>Prénom
    <input type="text" name="prenom" required value='<c:out value="${item.prenom}"/>'></label>
<label>Nom
    <input type="text" name="nom" required value='<c:out value="${item.nom}"/>'></label>
<label>Courriel
    <input type="email" name="email" required value='<c:out value="${item.email}"/>'></label>
<label>Téléphone
    <input type="text" name="telephone" required value='<c:out value="${item.telephone}"/>'></label>
<label>Adresse
    <input type="text" name="adresse" required value='<c:out value="${item.adresse}"/>'></label>
<label>Numéro de permis
    <input type="text" name="permis" required value='<c:out value="${item.permis}"/>'></label>
    <button name="action" value="save">Enregistrer</button>
</form>
<%@ include file="../footer.jspf" %>
