<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - Entreprise</title>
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
                        <a class="nav-link active" href="dashboard">
                            <i class="fas fa-home me-1"></i>Tableau de bord
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="search">
                            <i class="fas fa-search me-1"></i>Rechercher des candidats
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="applications">
                            <i class="fas fa-file-alt me-1"></i>Candidatures reçues
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="offer">
                            <i class="fas fa-plus-circle me-1"></i>Publier une offre
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/logout">
                            <i class="fas fa-sign-out-alt me-1"></i>Déconnexion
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
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <div class="row">
            <div class="col-12">
                <h2 class="mb-4">
                    <i class="fas fa-chart-line me-2"></i>Tableau de bord Entreprise
                </h2>
            </div>
        </div>

        <c:if test="${param.offerCreated}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Offre d'emploi créée avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.success eq 'offreSupprimee'}">
            <div class="alert alert-info alert-dismissible fade show">
                <i class="fas fa-info-circle me-2"></i>Offre supprimée avec succès.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Statistics Cards -->
        <div class="row mb-4">
            <div class="col-md-4 mb-3">
                <div class="stat-card">
                    <h3><i class="fas fa-briefcase me-2"></i>${myOffers.size()}</h3>
                    <p>Offres publiées</p>
                </div>
            </div>
            <div class="col-md-4 mb-3">
                <div class="stat-card" style="background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);">
                    <h3><i class="fas fa-users me-2"></i>${totalApplications}</h3>
                    <p>Candidatures reçues</p>
                </div>
            </div>
            <div class="col-md-4 mb-3">
                <div class="stat-card" style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);">
                    <h3><i class="fas fa-clock me-2"></i>${pendingApplications}</h3>
                    <p>En attente</p>
                </div>
            </div>
        </div>

        <div class="d-flex justify-content-between mb-4">
            <h3><i class="fas fa-list me-2"></i>Mes offres d'emploi</h3>
            <a href="offer" class="btn btn-primary">
                <i class="fas fa-plus-circle me-2"></i>Créer une nouvelle offre
            </a>
        </div>

        <div class="card shadow-sm">
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th><i class="fas fa-briefcase me-2"></i>Titre</th>
                                <th><i class="fas fa-file-contract me-2"></i>Type</th>
                                <th><i class="fas fa-map-marker-alt me-2"></i>Localisation</th>
                                <th><i class="fas fa-calendar me-2"></i>Date de publication</th>
                                <th><i class="fas fa-users me-2"></i>Candidatures</th>
                                <th><i class="fas fa-cog me-2"></i>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${myOffers}" var="offer">
                                <tr>
                                    <td><strong>${offer.title}</strong></td>
                                    <td><span class="badge bg-info">${offer.contractType}</span></td>
                                    <td>${offer.location}</td>
                                    <td><small>${offer.publishedDate}</small></td>
                                    <td>
                                        <span class="badge bg-primary">${offer.applicationCount} candidatures</span>
                                    </td>
                                    <td>
                                        <a href="applications?offerId=${offer.id}" class="btn btn-sm btn-outline-primary me-2" title="Voir les candidatures">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <form action="${pageContext.request.contextPath}/offer/delete" method="post" style="display:inline;">
                                            <input type="hidden" name="id" value="${offer.id}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                    onclick="return confirm('Êtes-vous sûr de vouloir supprimer cette offre ?')" title="Supprimer">
                                                <i class="fas fa-trash"></i>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <c:if test="${empty myOffers}">
                    <div class="alert alert-info text-center">
                        <i class="fas fa-info-circle fa-3x mb-3"></i>
                        <h4>Aucune offre d'emploi publiée</h4>
                        <p>Commencez par créer votre première offre d'emploi !</p>
                        <a href="offer" class="btn btn-primary mt-3">
                            <i class="fas fa-plus-circle me-2"></i>Créer une offre
                        </a>
                    </div>
                </c:if>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
	<script>
    const contextPath = '${pageContext.request.contextPath}';
	</script>
	<script src="${pageContext.request.contextPath}/js/notification-badge.js"></script>
</body>
</html>