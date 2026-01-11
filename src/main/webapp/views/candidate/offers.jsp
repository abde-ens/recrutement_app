<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Offres d'emploi</title>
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
                    <li class="nav-item"><a class="nav-link" href="profile">Profil</a></li>
                    <li class="nav-item"><a class="nav-link active" href="offers">Offres d'emploi</a></li>
                    <li class="nav-item"><a class="nav-link" href="applications">Mes Candidatures</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                    <li class="nav-item">
                        <a class="nav-link position-relative" href="${pageContext.request.contextPath}/notifications">
                            <i class="fas fa-bell me-1"></i>Notifications
                            <span id="notification-badge" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="display:none;">0</span>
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
                    <i class="fas fa-search me-2"></i>Offres d'emploi disponibles
                </h2>
                <div class="alert alert-info">
                    <i class="fas fa-shield-alt me-2"></i>
                    Les noms des entreprises sont masqués pour votre protection. Ils seront révélés après validation de votre candidature par l'administrateur.
                </div>
            </div>
        </div>

        <div class="row">
            <c:forEach items="${offers}" var="offer">
                <c:set var="score" value="${matchingService.calculateMatchScore(candidate, offer)}" />
                <c:set var="hasApplied" value="${applicationDAO.hasApplied(candidate.id, offer.id)}" />

                <div class="col-md-6 mb-4">
                    <div class="card job-offer-card h-100">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <span class="badge bg-info">
                                <i class="fas fa-briefcase me-1"></i>${offer.contractType}
                            </span>
                            <c:choose>
                                <c:when test="${score > 70}">
                                    <span class="badge-match-high">
                                        <i class="fas fa-star me-1"></i>Match: ${score}%
                                    </span>
                                </c:when>
                                <c:when test="${score > 40}">
                                    <span class="badge-match-medium">
                                        <i class="fas fa-star me-1"></i>Match: ${score}%
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge-match-low">
                                        <i class="fas fa-star me-1"></i>Match: ${score}%
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="card-body">
                            <h5 class="card-title">${offer.title}</h5>
                            <h6 class="card-subtitle mb-3 text-muted">
                                <!-- ✅ NOM ANONYME -->
                                <i class="fas fa-building me-2"></i>
                                <span class="badge bg-secondary">Entreprise Confidentielle #${offer.id}</span>
                                <br>
                                <i class="fas fa-map-marker-alt me-2"></i>${offer.location}
                            </h6>
                            <p class="card-text">${offer.description}</p>
                            
                            <c:choose>
                                <c:when test="${hasApplied}">
                                    <button class="btn btn-secondary w-100" disabled>
                                        <i class="fas fa-check me-2"></i>Déjà candidaté
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <button type="button" class="btn btn-primary w-100" 
                                            data-bs-toggle="modal" 
                                            data-bs-target="#applyModal${offer.id}">
                                        <i class="fas fa-paper-plane me-2"></i>Postuler
                                    </button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="card-footer text-muted">
                            <i class="fas fa-calendar me-2"></i>Publié le: ${offer.publishedDate}
                        </div>
                    </div>
                </div>

                <!-- Modal de candidature -->
                <div class="modal fade" id="applyModal${offer.id}" tabindex="-1">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content">
                            <div class="modal-header">
                                <h5 class="modal-title">
                                    <i class="fas fa-paper-plane me-2"></i>Postuler à: ${offer.title}
                                </h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <form action="${pageContext.request.contextPath}/application/apply" method="post">
                                <div class="modal-body">
                                    <input type="hidden" name="offerId" value="${offer.id}">
                                    
                                    <div class="alert alert-info">
                                        <i class="fas fa-info-circle me-2"></i>
                                        Entreprise: <strong>Confidentielle (révélée après validation admin)</strong><br>
                                        Poste: <strong>${offer.title}</strong><br>
                                        Localisation: <strong>${offer.location}</strong>
                                    </div>

                                    <div class="mb-3">
                                        <label class="form-label fw-semibold">
                                            <i class="fas fa-envelope me-2"></i>Lettre de motivation (optionnelle)
                                        </label>
                                        <textarea name="coverLetter" class="form-control" rows="6" 
                                                  placeholder="Expliquez pourquoi vous êtes le candidat idéal..."></textarea>
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                        <i class="fas fa-times me-2"></i>Annuler
                                    </button>
                                    <button type="submit" class="btn btn-primary">
                                        <i class="fas fa-check me-2"></i>Envoyer ma candidature
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <c:if test="${empty offers}">
            <div class="alert alert-info text-center">
                <i class="fas fa-info-circle fa-3x mb-3"></i>
                <h4>Aucune offre d'emploi disponible</h4>
            </div>
        </c:if>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>const contextPath = '${pageContext.request.contextPath}';</script>
    <script src="${pageContext.request.contextPath}/js/notification-badge.js"></script>
</body>
</html>