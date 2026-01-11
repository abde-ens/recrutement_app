<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes Candidatures</title>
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
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="profile">
                            <i class="fas fa-user me-1"></i>Profil
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="offers">
                            <i class="fas fa-briefcase me-1"></i>Offres d'emploi
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="applications">
                            <i class="fas fa-file-alt me-1"></i>Mes Candidatures
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/candidate/interviews">
                            <i class="fas fa-calendar-alt me-1"></i>Entretiens
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link position-relative" href="${pageContext.request.contextPath}/notifications">
                            <i class="fas fa-bell me-1"></i>Notifications
                            <span id="notification-badge" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="display:none;">
                                0
                            </span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/logout">
                            <i class="fas fa-sign-out-alt me-1"></i>Déconnexion
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <div class="row">
            <div class="col-12">
                <h2 class="mb-4">
                    <i class="fas fa-folder-open me-2"></i>Mes Candidatures
                </h2>
            </div>
        </div>

        <c:if test="${param.success eq 'applied'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Candidature envoyée avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.success eq 'deleted'}">
            <div class="alert alert-info alert-dismissible fade show">
                <i class="fas fa-info-circle me-2"></i>Candidature supprimée.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Tabs pour filtrer les candidatures -->
        <ul class="nav nav-tabs mb-4" id="applicationTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="all-tab" data-bs-toggle="tab" data-bs-target="#all" type="button">
                    <i class="fas fa-list me-2"></i>Toutes (${applications.size()})
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="pending-tab" data-bs-toggle="tab" data-bs-target="#pending" type="button">
                    <i class="fas fa-clock me-2"></i>En attente
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="accepted-tab" data-bs-toggle="tab" data-bs-target="#accepted" type="button">
                    <i class="fas fa-check-circle me-2"></i>Acceptées
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="rejected-tab" data-bs-toggle="tab" data-bs-target="#rejected" type="button">
                    <i class="fas fa-times-circle me-2"></i>Refusées
                </button>
            </li>
        </ul>

        <div class="tab-content" id="applicationTabContent">
            <!-- Toutes les candidatures -->
            <div class="tab-pane fade show active" id="all" role="tabpanel">
                <div class="row">
                    <c:forEach items="${applications}" var="app">
                        <div class="col-md-6 mb-4">
                            <div class="card h-100 shadow-sm">
                                <div class="card-header d-flex justify-content-between align-items-center">
                                    <span><i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}</span>
                                    <c:choose>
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
                                    <h6 class="text-muted mb-3">
                                        <i class="fas fa-building me-2"></i>${app.jobOffer.enterprise.name}
                                        <br>
                                        <i class="fas fa-map-marker-alt me-2"></i>${app.jobOffer.location}
                                    </h6>
                                    
                                    <p><strong>Type de contrat:</strong> 
                                        <span class="badge bg-info">${app.jobOffer.contractType}</span>
                                    </p>
                                    
                                    <c:if test="${not empty app.coverLetter}">
                                        <p><strong>Lettre de motivation:</strong></p>
                                        <p class="text-muted small">${app.coverLetter}</p>
                                    </c:if>
                                    
                                    <hr>
                                    
                                    <!-- ✅ BOUTON MESSAGERIE pour candidatures acceptées -->
                                    <c:if test="${app.status eq 'ACCEPTEE'}">
                                        <a href="${pageContext.request.contextPath}/messages?applicationId=${app.id}" 
                                           class="btn btn-primary w-100 mb-2">
                                            <i class="fas fa-comments me-2"></i>Envoyer un message à l'entreprise
                                        </a>
                                    </c:if>
                                    
                                    <div class="d-flex justify-content-between align-items-center">
                                        <small class="text-muted">
                                            <i class="fas fa-calendar me-1"></i>Candidaté le: ${app.applicationDate}
                                        </small>
                                        <form action="${pageContext.request.contextPath}/application/delete" 
                                              method="post" style="display:inline;">
                                            <input type="hidden" name="id" value="${app.id}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                    onclick="return confirm('Êtes-vous sûr de vouloir retirer cette candidature ?')">
                                                <i class="fas fa-trash me-1"></i>Retirer
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- Candidatures en attente -->
            <div class="tab-pane fade" id="pending" role="tabpanel">
                <div class="row">
                    <c:set var="hasPending" value="false"/>
                    <c:forEach items="${applications}" var="app">
                        <c:if test="${app.status eq 'EN_ATTENTE'}">
                            <c:set var="hasPending" value="true"/>
                            <div class="col-md-6 mb-4">
                                <div class="card h-100 shadow-sm">
                                    <div class="card-header d-flex justify-content-between align-items-center">
                                        <span><i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}</span>
                                        <span class="badge-status status-en-attente">
                                            <i class="fas fa-clock me-1"></i>En attente
                                        </span>
                                    </div>
                                    <div class="card-body">
                                        <h6 class="text-muted mb-3">
                                            <i class="fas fa-building me-2"></i>${app.jobOffer.enterprise.name}
                                            <br>
                                            <i class="fas fa-map-marker-alt me-2"></i>${app.jobOffer.location}
                                        </h6>
                                        
                                        <p><strong>Type de contrat:</strong> 
                                            <span class="badge bg-info">${app.jobOffer.contractType}</span>
                                        </p>
                                        
                                        <c:if test="${not empty app.coverLetter}">
                                            <p><strong>Lettre de motivation:</strong></p>
                                            <p class="text-muted small">${app.coverLetter}</p>
                                        </c:if>
                                        
                                        <hr>
                                        
                                        <div class="d-flex justify-content-between align-items-center">
                                            <small class="text-muted">
                                                <i class="fas fa-calendar me-1"></i>Candidaté le: ${app.applicationDate}
                                            </small>
                                            <form action="${pageContext.request.contextPath}/application/delete" 
                                                  method="post" style="display:inline;">
                                                <input type="hidden" name="id" value="${app.id}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                        onclick="return confirm('Êtes-vous sûr de vouloir retirer cette candidature ?')">
                                                    <i class="fas fa-trash me-1"></i>Retirer
                                                </button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                    </c:forEach>
                    <c:if test="${!hasPending}">
                        <div class="col-12">
                            <div class="alert alert-info text-center">
                                <i class="fas fa-info-circle me-2"></i>Aucune candidature en attente
                            </div>
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- Candidatures acceptées -->
            <div class="tab-pane fade" id="accepted" role="tabpanel">
                <div class="row">
                    <c:set var="hasAccepted" value="false"/>
                    <c:forEach items="${applications}" var="app">
                        <c:if test="${app.status eq 'ACCEPTEE'}">
                            <c:set var="hasAccepted" value="true"/>
                            <div class="col-md-6 mb-4">
                                <div class="card h-100 shadow-sm border-success">
                                    <div class="card-header d-flex justify-content-between align-items-center">
                                        <span><i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}</span>
                                        <span class="badge-status status-acceptee">
                                            <i class="fas fa-check-circle me-1"></i>Acceptée
                                        </span>
                                    </div>
                                    <div class="card-body">
                                        <h6 class="text-muted mb-3">
                                            <i class="fas fa-building me-2"></i>${app.jobOffer.enterprise.name}
                                            <br>
                                            <i class="fas fa-map-marker-alt me-2"></i>${app.jobOffer.location}
                                        </h6>
                                        
                                        <p><strong>Type de contrat:</strong> 
                                            <span class="badge bg-info">${app.jobOffer.contractType}</span>
                                        </p>
                                        
                                        <c:if test="${not empty app.coverLetter}">
                                            <p><strong>Lettre de motivation:</strong></p>
                                            <p class="text-muted small">${app.coverLetter}</p>
                                        </c:if>
                                        
                                        <hr>
                                        
                                        <!-- ✅ BOUTON MESSAGERIE pour candidatures acceptées -->
                                        <a href="${pageContext.request.contextPath}/messages?applicationId=${app.id}" 
                                           class="btn btn-primary w-100 mb-2">
                                            <i class="fas fa-comments me-2"></i>Envoyer un message à l'entreprise
                                        </a>
                                        
                                        <div class="d-flex justify-content-between align-items-center">
                                            <small class="text-muted">
                                                <i class="fas fa-calendar me-1"></i>Candidaté le: ${app.applicationDate}
                                            </small>
                                            <div class="text-success fw-bold">
                                                <i class="fas fa-thumbs-up me-1"></i>Félicitations !
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                    </c:forEach>
                    <c:if test="${!hasAccepted}">
                        <div class="col-12">
                            <div class="alert alert-info text-center">
                                <i class="fas fa-info-circle me-2"></i>Aucune candidature acceptée
                            </div>
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- Candidatures refusées -->
            <div class="tab-pane fade" id="rejected" role="tabpanel">
                <div class="row">
                    <c:set var="hasRejected" value="false"/>
                    <c:forEach items="${applications}" var="app">
                        <c:if test="${app.status eq 'REFUSEE'}">
                            <c:set var="hasRejected" value="true"/>
                            <div class="col-md-6 mb-4">
                                <div class="card h-100 shadow-sm border-danger">
                                    <div class="card-header d-flex justify-content-between align-items-center">
                                        <span><i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}</span>
                                        <span class="badge-status status-refusee">
                                            <i class="fas fa-times-circle me-1"></i>Refusée
                                        </span>
                                    </div>
                                    <div class="card-body">
                                        <h6 class="text-muted mb-3">
                                            <i class="fas fa-building me-2"></i>${app.jobOffer.enterprise.name}
                                            <br>
                                            <i class="fas fa-map-marker-alt me-2"></i>${app.jobOffer.location}
                                        </h6>
                                        
                                        <p><strong>Type de contrat:</strong> 
                                            <span class="badge bg-info">${app.jobOffer.contractType}</span>
                                        </p>
                                        
                                        <c:if test="${not empty app.coverLetter}">
                                            <p><strong>Lettre de motivation:</strong></p>
                                            <p class="text-muted small">${app.coverLetter}</p>
                                        </c:if>
                                        
                                        <hr>
                                        
                                        <div class="d-flex justify-content-between align-items-center">
                                            <small class="text-muted">
                                                <i class="fas fa-calendar me-1"></i>Candidaté le: ${app.applicationDate}
                                            </small>
                                            <form action="${pageContext.request.contextPath}/application/delete" 
                                                  method="post" style="display:inline;">
                                                <input type="hidden" name="id" value="${app.id}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                        onclick="return confirm('Êtes-vous sûr de vouloir retirer cette candidature ?')">
                                                    <i class="fas fa-trash me-1"></i>Retirer
                                                </button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                    </c:forEach>
                    <c:if test="${!hasRejected}">
                        <div class="col-12">
                            <div class="alert alert-info text-center">
                                <i class="fas fa-info-circle me-2"></i>Aucune candidature refusée
                            </div>
                        </div>
                    </c:if>
                </div>
            </div>
        </div>

        <!-- Message si aucune candidature -->
        <c:if test="${empty applications}">
            <div class="alert alert-info text-center">
                <i class="fas fa-inbox fa-3x mb-3"></i>
                <h4>Aucune candidature pour le moment</h4>
                <p>Consultez les offres d'emploi disponibles et postulez !</p>
                <a href="offers" class="btn btn-primary mt-3">
                    <i class="fas fa-search me-2"></i>Voir les offres
                </a>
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