<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rechercher des candidats</title>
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
                        <a class="nav-link" href="dashboard">
                            <i class="fas fa-home me-1"></i>Tableau de bord
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="search">
                            <i class="fas fa-search me-1"></i>Rechercher des candidats
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="applications">
                            <i class="fas fa-file-alt me-1"></i>Candidatures reçues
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
                    <i class="fas fa-search me-2"></i>Base de données des candidats
                </h2>
            </div>
        </div>

        <div class="row">
            <c:forEach items="${candidates}" var="c">
                <div class="col-md-4 mb-4">
                    <div class="card h-100 shadow-sm">
                        <div class="card-body">
                            <div class="text-center mb-3">
                                <i class="fas fa-user-circle fa-4x text-primary"></i>
                            </div>
                            <h5 class="card-title text-center">${c.name}</h5>
                            <h6 class="card-subtitle mb-3 text-center text-muted">
                                <i class="fas fa-briefcase me-2"></i>${c.title}
                            </h6>
                            
                            <hr>
                            
                            <p class="card-text">
                                <strong><i class="fas fa-code me-2"></i>Compétences:</strong><br>
                                <c:choose>
                                    <c:when test="${not empty c.skills}">
                                        <c:forEach items="${c.skills.split(',')}" var="skill" varStatus="status">
                                            <span class="badge bg-secondary me-1 mb-1">${skill.trim()}</span>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-muted">Non spécifié</span>
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            
                            <p class="card-text">
                                <strong><i class="fas fa-envelope me-2"></i>Contact:</strong><br>
                                <a href="mailto:${c.email}" class="text-decoration-none">${c.email}</a>
                            </p>
                            
                            <c:if test="${not empty c.phoneNumber}">
                                <p class="card-text">
                                    <strong><i class="fas fa-phone me-2"></i>Téléphone:</strong><br>
                                    ${c.phoneNumber}
                                </p>
                            </c:if>
                            
                            <c:if test="${not empty c.cvUrl}">
                                <a href="${pageContext.request.contextPath}/${c.cvUrl}" 
                                   target="_blank" class="btn btn-outline-primary btn-sm w-100 mt-2">
                                    <i class="fas fa-file-pdf me-2"></i>Télécharger le CV
                                </a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <c:if test="${empty candidates}">
            <div class="alert alert-info text-center">
                <i class="fas fa-info-circle fa-3x mb-3"></i>
                <h4>Aucun candidat disponible pour le moment</h4>
                <p>La base de données des candidats est vide.</p>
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