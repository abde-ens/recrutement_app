<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Planifier un entretien</title>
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
                    <li class="nav-item"><a class="nav-link active" href="accepted-applications">Planifier entretiens</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-calendar-plus me-2"></i>Planifier un entretien
        </h2>

        <div class="alert alert-info">
            <i class="fas fa-info-circle me-2"></i>
            <strong>Instructions :</strong> Sélectionnez une candidature acceptée et définissez le créneau d'entretien.
            Un canal vidéo Agora sera automatiquement créé pour l'entretien. L'administrateur validera et informera le candidat.
        </div>

        <c:if test="${param.success eq 'scheduled'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Entretien proposé avec succès ! L'administrateur va maintenant informer le candidat.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <c:choose>
                <c:when test="${not empty acceptedApplications}">
                    <c:forEach items="${acceptedApplications}" var="app">
                        <div class="col-md-6 mb-4">
                            <div class="card border-success shadow-sm">
                                <div class="card-header bg-success text-white">
                                    <h5 class="mb-0">
                                        <i class="fas fa-user-check me-2"></i>${app.candidate.name}
                                    </h5>
                                    <small>Poste : ${app.jobOffer.title}</small>
                                </div>
                                <div class="card-body">
                                    <div class="mb-3">
                                        <p><strong><i class="fas fa-envelope me-2"></i>Email :</strong> ${app.candidate.email}</p>
                                        <p><strong><i class="fas fa-phone me-2"></i>Téléphone :</strong> ${app.candidate.phoneNumber}</p>
                                        <p><strong><i class="fas fa-briefcase me-2"></i>Titre :</strong> ${app.candidate.title}</p>
                                    </div>

                                    <hr>

                                    <button type="button" class="btn btn-primary w-100" data-bs-toggle="modal" data-bs-target="#scheduleModal${app.id}">
                                        <i class="fas fa-calendar-alt me-2"></i>Définir le créneau d'entretien
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Modal pour planifier l'entretien -->
                        <div class="modal fade" id="scheduleModal${app.id}" tabindex="-1">
                            <div class="modal-dialog modal-lg">
                                <div class="modal-content">
                                    <div class="modal-header bg-primary text-white">
                                        <h5 class="modal-title">
                                            <i class="fas fa-calendar-plus me-2"></i>Planifier l'entretien
                                        </h5>
                                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                                    </div>
                                    <form action="${pageContext.request.contextPath}/enterprise/interview/schedule" method="post">
                                        <div class="modal-body">
                                            <input type="hidden" name="applicationId" value="${app.id}">

                                            <div class="alert alert-info">
                                                <strong>Candidat :</strong> ${app.candidate.name}<br>
                                                <strong>Poste :</strong> ${app.jobOffer.title}
                                            </div>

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

                                            <div class="mb-3">
                                                <label class="form-label fw-semibold">
                                                    <i class="fas fa-sticky-note me-2"></i>Notes (optionnel)
                                                </label>
                                                <textarea name="notes" class="form-control" rows="3" placeholder="Ajoutez des notes pour l'entretien..."></textarea>
                                            </div>
                                        </div>
                                        <div class="modal-footer">
                                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                                <i class="fas fa-times me-2"></i>Annuler
                                            </button>
                                            <button type="submit" class="btn btn-success">
                                                <i class="fas fa-check me-2"></i>Proposer cet entretien
                                            </button>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="col-12">
                        <div class="alert alert-warning text-center">
                            <i class="fas fa-info-circle fa-3x mb-3"></i>
                            <h4>Aucune candidature acceptée en attente d'entretien</h4>
                            <p>Les candidatures acceptées apparaîtront ici pour que vous puissiez planifier les entretiens.</p>
                            <a href="${pageContext.request.contextPath}/enterprise/applications" class="btn btn-primary mt-3">
                                <i class="fas fa-arrow-left me-2"></i>Retour aux candidatures
                            </a>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Info Agora -->
        <div class="card mt-4">
            <div class="card-header bg-info text-white">
                <h6 class="mb-0">
                    <i class="fas fa-video me-2"></i>À propos de l'appel vidéo
                </h6>
            </div>
            <div class="card-body">
                <p class="mb-2"><i class="fas fa-check-circle text-success me-2"></i>Un canal vidéo Agora sera automatiquement créé pour chaque entretien</p>
                <p class="mb-2"><i class="fas fa-check-circle text-success me-2"></i>Le candidat pourra rejoindre l'appel 15 minutes avant l'heure prévue</p>
                <p class="mb-0"><i class="fas fa-check-circle text-success me-2"></i>Vous recevrez un accès en tant qu'hôte de la réunion</p>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>