<%@ include file="../header.jspf" %>
<a href="${ctx}/rentals">← Locations</a>
<h1>${empty item ? 'Ajouter' : 'Modifier'} une location</h1>
<p>Chaque journée est facturée, y compris le dernier jour.</p>
<form class="panel" method="post" action="${ctx}/rentals">
    <input type="hidden" name="token" value="${sessionScope.token}">
    <input type="hidden" name="id" value="${item.id}">
<c:if test="${admin}"><label>Client
    <select name="client_id" required>
        <option value="">Choisir</option>
        <c:forEach items="${clients}" var="opt">
            <option value="${opt.id}" ${item.client_id eq opt.id ? 'selected' : ''}><c:out value="${opt.libelle}"/></option>
        </c:forEach>
    </select></label></c:if>
<label>Véhicule
    <select name="vehicule_id" required>
        <option value="">Choisir</option>
        <c:forEach items="${vehicles}" var="opt">
            <option value="${opt.id}" ${(empty item ? param.vehicle : item.vehicule_id) eq opt.id ? 'selected' : ''}><c:out value="${opt.libelle}"/></option>
        </c:forEach>
    </select></label>
<label>Premier jour
    <input type="date" name="debut" required value='<c:out value="${item.debut}"/>'></label>
<label>Dernier jour
    <input type="date" name="fin" required value='<c:out value="${item.fin}"/>'></label>
<c:if test="${admin}"><label>État
    <select name="statut">
        <option value="RESERVEE" ${item.statut eq 'RESERVEE' ? 'selected' : ''}>RESERVEE</option>
        <option value="EN_COURS" ${item.statut eq 'EN_COURS' ? 'selected' : ''}>EN COURS</option>
        <option value="TERMINEE" ${item.statut eq 'TERMINEE' ? 'selected' : ''}>TERMINEE</option>
        <option value="ANNULEE" ${item.statut eq 'ANNULEE' ? 'selected' : ''}>ANNULEE</option>
    </select></label></c:if>
    <button name="action" value="save">Enregistrer</button>
</form>
<%@ include file="../footer.jspf" %>

