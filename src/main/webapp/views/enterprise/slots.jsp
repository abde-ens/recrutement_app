<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Créneaux d'entretien</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container">
            <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/index.jsp">
                <i class="fas fa-briefcase me-2"></i>Recrutement Pro
            </a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><a class="nav-link" href="dashboard">Tableau de bord</a></li>
                    <li class="nav-item"><a class="nav-link" href="applications">Candidatures</a></li>
                    <li class="nav-item"><a class="nav-link active" href="slots">Créneaux d'entretien</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-calendar-alt me-2"></i>Mes créneaux d'entretien
        </h2>

        <div class="alert alert-info">
            <i class="fas fa-info-circle me-2"></i>
            Définissez vos disponibilités pour les entretiens. L'administrateur utilisera ces créneaux pour planifier les entretiens avec les candidats acceptés.
        </div>

        <c:if test="${param.success eq 'added'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Créneau ajouté avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.success eq 'deleted'}">
            <div class="alert alert-info alert-dismissible fade show">
                <i class="fas fa-info-circle me-2"></i>Créneau supprimé.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.error eq 'inuse'}">
            <div class="alert alert-danger alert-dismissible fade show">
                <i class="fas fa-exclamation-circle me-2"></i>Ce créneau est déjà utilisé pour un entretien et ne peut pas être supprimé.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Formulaire d'ajout de créneau -->
        <div class="card mb-4 shadow-sm">
            <div class="card-header bg-primary text-white">
                <h5 class="mb-0">
                    <i class="fas fa-plus-circle me-2"></i>Ajouter un créneau disponible
                </h5>
            </div>
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/enterprise/slot/add" method="post">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">
                                <i class="fas fa-clock me-2"></i>Début de l'entretien
                            </label>
                            <input type="datetime-local" name="startTime" class="form-control" required 
                                   min="<%= java.time.LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")) %>">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">
                                <i class="fas fa-clock me-2"></i>Fin de l'entretien
                            </label>
                            <input type="datetime-local" name="endTime" class="form-control" required 
                                   min="<%= java.time.LocalDateTime.now().format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")) %>">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-plus-circle me-2"></i>Ajouter ce créneau
                    </button>
                </form>
            </div>
        </div>

        <!-- Liste des créneaux disponibles -->
        <div class="card shadow-sm">
            <div class="card-header">
                <h5 class="mb-0">
                    <i class="fas fa-list me-2"></i>Mes créneaux disponibles
                    <span class="badge bg-success">${slots.size()}</span>
                </h5>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty slots}">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th><i class="fas fa-calendar me-2"></i>Date</th>
                                        <th><i class="fas fa-clock me-2"></i>Heure de début</th>
                                        <th><i class="fas fa-clock me-2"></i>Heure de fin</th>
                                        <th><i class="fas fa-hourglass-half me-2"></i>Durée</th>
                                        <th><i class="fas fa-check-circle me-2"></i>Statut</th>
                                        <th><i class="fas fa-cog me-2"></i>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${slots}" var="slot">
                                        <tr>
                                            <td>
                                                <strong>
                                                    <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(
                                                        java.sql.Timestamp.valueOf(
                                                            ((com.recrutement.model.InterviewSlot)pageContext.getAttribute("slot", PageContext.PAGE_SCOPE)).getStartTime()
                                                        )
                                                    ) %>
                                                </strong>
                                            </td>
                                            <td>
                                                <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                    java.sql.Timestamp.valueOf(
                                                        ((com.recrutement.model.InterviewSlot)pageContext.getAttribute("slot", PageContext.PAGE_SCOPE)).getStartTime()
                                                    )
                                                ) %>
                                            </td>
                                            <td>
                                                <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                    java.sql.Timestamp.valueOf(
                                                        ((com.recrutement.model.InterviewSlot)pageContext.getAttribute("slot", PageContext.PAGE_SCOPE)).getEndTime()
                                                    )
                                                ) %>
                                            </td>
                                            <td>
                                                <% 
                                                    com.recrutement.model.InterviewSlot currentSlot = (com.recrutement.model.InterviewSlot)pageContext.getAttribute("slot", PageContext.PAGE_SCOPE);
                                                    long duration = java.time.Duration.between(currentSlot.getStartTime(), currentSlot.getEndTime()).toMinutes();
                                                %>
                                                <%= duration %> minutes
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${slot.available}">
                                                        <span class="badge bg-success">
                                                            <i class="fas fa-check me-1"></i>Disponible
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary">
                                                            <i class="fas fa-ban me-1"></i>Utilisé
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:if test="${slot.available}">
                                                    <form action="${pageContext.request.contextPath}/enterprise/slot/delete" 
                                                          method="post" style="display:inline;">
                                                        <input type="hidden" name="id" value="${slot.id}">
                                                        <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                                onclick="return confirm('Êtes-vous sûr de vouloir supprimer ce créneau ?')">
                                                            <i class="fas fa-trash"></i>
                                                        </button>
                                                    </form>
                                                </c:if>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="alert alert-warning text-center">
                            <i class="fas fa-calendar-times fa-3x mb-3"></i>
                            <h4>Aucun créneau disponible</h4>
                            <p>Ajoutez vos disponibilités pour permettre la planification d'entretiens.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>