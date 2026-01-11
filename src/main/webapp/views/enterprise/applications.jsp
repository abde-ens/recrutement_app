<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Candidatures reçues</title>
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
                    <li class="nav-item"><a class="nav-link" href="search">Rechercher</a></li>
                    <li class="nav-item"><a class="nav-link active" href="applications">Candidatures</a></li>
                    <li class="nav-item"><a class="nav-link" href="slots">Créneaux d'entretien</a></li>
                    <li class="nav-item">
                        <a class="nav-link position-relative" href="${pageContext.request.contextPath}/notifications">
                            <i class="fas fa-bell me-1"></i>Notifications
                            <span id="notification-badge" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="display:none;">0</span>
                        </a>
                    </li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-inbox me-2"></i>Candidatures reçues
        </h2>

        <div class="alert alert-warning">
            <i class="fas fa-shield-alt me-2"></i>
            <strong>Confidentialité:</strong> Les identités des candidats sont masquées jusqu'à validation par l'administrateur. 
            Une fois validées, vous pourrez voir leurs informations complètes et décider de les accepter ou refuser.
        </div>

        <c:if test="${param.success eq 'statusUpdated'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Statut de la candidature mis à jour avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <c:forEach items="${applications}" var="app">
                <div class="col-md-6 mb-4">
                    <div class="card h-100 shadow-sm ${app.adminValidated ? 'border-success' : 'border-warning'}">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <span><i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}</span>
                            <c:choose>
                                <c:when test="${!app.adminValidated}">
                                    <span class="badge bg-warning text-dark">
                                        <i class="fas fa-clock me-1"></i>En attente validation admin
                                    </span>
                                </c:when>
                                <c:when test="${app.status eq 'EN_ATTENTE'}">
                                    <span class="badge-status status-en-attente">
                                        <i class="fas fa-clock me-1"></i>En attente
                                    </span>
                                </c:when>
                                <c:when test="${app.status eq 'ACCEPTEE'}">
                                    <span class="badge-status status-acceptee">
                                        <i class="fas fa-check-circle me-1"></i>Acceptée
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge-status status-refusee">
                                        <i class="fas fa-times-circle me-1"></i>Refusée
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="card-body">
                            <c:choose>
                                <c:when test="${!app.adminValidated}">
                                    <!-- ✅ CANDIDAT ANONYME -->
                                    <div class="d-flex align-items-center mb-3">
                                        <i class="fas fa-user-secret fa-3x text-muted me-3"></i>
                                        <div>
                                            <h5 class="mb-0">Candidat Anonyme #${app.id}</h5>
                                            <p class="text-muted mb-0">
                                                <i class="fas fa-shield-alt me-1"></i>Identité masquée
                                            </p>
                                        </div>
                                    </div>

                                    <div class="alert alert-info">
                                        <i class="fas fa-info-circle me-2"></i>
                                        Cette candidature est en cours de validation par l'administrateur. 
                                        Vous pourrez consulter le profil complet du candidat après validation.
                                    </div>

                                    <c:if test="${not empty app.coverLetter}">
                                        <hr>
                                        <p><strong>Lettre de motivation:</strong></p>
                                        <p class="text-muted small">${app.coverLetter}</p>
                                    </c:if>
                                </c:when>
                                <c:otherwise>
                                    <!-- ✅ CANDIDAT RÉVÉLÉ -->
                                    <div class="d-flex align-items-center mb-3">
                                        <i class="fas fa-user-circle fa-3x text-primary me-3"></i>
                                        <div>
                                            <h5 class="mb-0">${app.candidate.name}</h5>
                                            <p class="text-muted mb-0">
                                                <i class="fas fa-briefcase me-1"></i>${app.candidate.title}
                                            </p>
                                        </div>
                                    </div>

                                    <c:if test="${not empty app.adminNotes}">
                                        <div class="alert alert-success">
                                            <i class="fas fa-check-circle me-2"></i>
                                            <strong>Note admin:</strong> ${app.adminNotes}
                                        </div>
                                    </c:if>

                                    <hr>

                                    <p><strong>Compétences:</strong></p>
                                    <c:choose>
                                        <c:when test="${not empty app.candidate.skills}">
                                            <c:forEach items="${app.candidate.skills.split(',')}" var="skill">
                                                <span class="badge bg-secondary me-1 mb-1">${skill.trim()}</span>
                                            </c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted">Non spécifié</span>
                                        </c:otherwise>
                                    </c:choose>

                                    <hr>

                                    <p><strong>Contact:</strong></p>
                                    <p class="mb-1">
                                        <i class="fas fa-envelope me-2"></i>
                                        <a href="mailto:${app.candidate.email}">${app.candidate.email}</a>
                                    </p>
                                    <c:if test="${not empty app.candidate.phoneNumber}">
                                        <p class="mb-1">
                                            <i class="fas fa-phone me-2"></i>${app.candidate.phoneNumber}
                                        </p>
                                    </c:if>

                                    <c:if test="${not empty app.coverLetter}">
                                        <hr>
                                        <p><strong>Lettre de motivation:</strong></p>
                                        <p class="text-muted small">${app.coverLetter}</p>
                                    </c:if>

                                    <c:if test="${not empty app.candidate.cvUrl}">
                                        <a href="${pageContext.request.contextPath}/${app.candidate.cvUrl}" 
                                           target="_blank" class="btn btn-outline-info btn-sm w-100 mt-2">
                                            <i class="fas fa-file-pdf me-2"></i>Télécharger le CV
                                        </a>
                                    </c:if>

                                    <a href="${pageContext.request.contextPath}/enterprise/candidate/profile?id=${app.candidate.id}" 
                                       class="btn btn-outline-primary btn-sm w-100 mt-2">
                                        <i class="fas fa-user me-2"></i>Voir le profil complet
                                    </a>

                                    <!-- ✅ BOUTON MESSAGERIE pour candidatures acceptées -->
                                    <c:if test="${app.status eq 'ACCEPTEE'}">
                                        <a href="${pageContext.request.contextPath}/messages?applicationId=${app.id}" 
                                           class="btn btn-success btn-sm w-100 mt-2">
                                            <i class="fas fa-comments me-2"></i>Envoyer un message au candidat
                                        </a>
                                    </c:if>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="card-footer">
                            <small class="text-muted">
                                <i class="fas fa-calendar me-1"></i>Reçue le: ${app.applicationDate}
                            </small>
                            
                            <!-- ✅ Actions uniquement si validé par admin -->
                            <c:if test="${app.adminValidated && app.status eq 'EN_ATTENTE'}">
                                <div class="btn-group w-100 mt-2">
                                    <form action="${pageContext.request.contextPath}/application/status" method="post" style="flex:1;">
                                        <input type="hidden" name="id" value="${app.id}">
                                        <input type="hidden" name="status" value="ACCEPTEE">
                                        <button type="submit" class="btn btn-success w-100">
                                            <i class="fas fa-check me-1"></i>Accepter
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/application/status" method="post" style="flex:1;">
                                        <input type="hidden" name="id" value="${app.id}">
                                        <input type="hidden" name="status" value="REFUSEE">
                                        <button type="submit" class="btn btn-danger w-100">
                                            <i class="fas fa-times me-1"></i>Refuser
                                        </button>
                                    </form>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <c:if test="${empty applications}">
            <div class="alert alert-info text-center">
                <i class="fas fa-inbox fa-3x mb-3"></i>
                <h4>Aucune candidature reçue</h4>
            </div>
        </c:if>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const contextPath = '${pageContext.request.contextPath}';
    </script>
    <script src="${pageContext.request.contextPath}/js/notification-badge.js"></script>
</body>
</html>