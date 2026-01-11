<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mon Profil - Candidat</title>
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
                        <a class="nav-link active" href="profile">
                            <i class="fas fa-user me-1"></i>Profil
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="offers">
                            <i class="fas fa-briefcase me-1"></i>Offres d'emploi
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="applications">
                            <i class="fas fa-file-alt me-1"></i>Mes Candidatures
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
                    <i class="fas fa-user-circle me-2"></i>Mon Profil
                </h2>
            </div>
        </div>

        <c:if test="${param.updated}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Profil mis à jour avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${not empty requestScope.error}">
            <div class="alert alert-danger alert-dismissible fade show">
                <i class="fas fa-exclamation-circle me-2"></i>${requestScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <div class="col-md-4">
                <div class="card shadow-sm mb-4">
                    <div class="card-body text-center">
                        <div class="mb-3">
                            <i class="fas fa-user-circle fa-5x text-primary"></i>
                        </div>
                        <h4>${sessionScope.user.name}</h4>
                        <p class="text-muted">${sessionScope.user.email}</p>
                        <c:if test="${not empty sessionScope.user.title}">
                            <span class="badge bg-primary mb-2">${sessionScope.user.title}</span>
                        </c:if>
                    </div>
                </div>

                <div class="card shadow-sm">
                    <div class="card-body">
                        <h5 class="card-title">
                            <i class="fas fa-file-pdf me-2"></i>Mon CV
                        </h5>
                        <c:choose>
                            <c:when test="${not empty sessionScope.user.cvUrl}">
                                <p class="text-success">
                                    <i class="fas fa-check-circle me-2"></i>CV téléchargé
                                </p>
                                <a href="${pageContext.request.contextPath}/${sessionScope.user.cvUrl}" 
                                   target="_blank" class="btn btn-outline-primary btn-sm w-100">
                                    <i class="fas fa-download me-2"></i>Télécharger mon CV
                                </a>
                            </c:when>
                            <c:otherwise>
                                <p class="text-warning">
                                    <i class="fas fa-exclamation-triangle me-2"></i>Aucun CV téléchargé
                                </p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <div class="col-md-8">
                <div class="card shadow-sm">
                    <div class="card-body">
                        <h5 class="card-title mb-4">
                            <i class="fas fa-edit me-2"></i>Modifier mes informations
                        </h5>

                        <form action="profile" method="post" enctype="multipart/form-data">
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-user me-2"></i>Nom complet
                                    </label>
                                    <input type="text" name="name" class="form-control" 
                                           value="${sessionScope.user.name}" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-phone me-2"></i>Téléphone
                                    </label>
                                    <input type="text" name="phone" class="form-control" 
                                           value="${sessionScope.user.phoneNumber}">
                                </div>
                            </div>

                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-briefcase me-2"></i>Titre du poste recherché
                                    </label>
                                    <input type="text" name="title" class="form-control" 
                                           value="${sessionScope.user.title}" 
                                           placeholder="ex: Développeur Java">
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-link me-2"></i>Lien CV (optionnel)
                                    </label>
                                    <input type="text" name="cvUrl" class="form-control" 
                                           value="${sessionScope.user.cvUrl}" 
                                           placeholder="https://...">
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-code me-2"></i>Compétences (séparées par des virgules)
                                </label>
                                <textarea name="skills" class="form-control" rows="4" 
                                          placeholder="Java, Spring Boot, MySQL, HTML, CSS...">${sessionScope.user.skills}</textarea>
                                <small class="text-muted">Ces compétences seront utilisées pour le matching avec les offres</small>
                            </div>
							<div class="mb-3">
    							<label class="form-label fw-semibold">
        							<i class="fas fa-graduation-cap me-2"></i>Diplômes (séparés par des virgules)
    							</label>
    						<textarea name="diplomas" class="form-control" rows="3" 
              				placeholder="Licence en Informatique, Master en Génie Logiciel...">${sessionScope.user.diplomas}</textarea>
							</div>
                            <div class="mb-4">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-upload me-2"></i>Télécharger votre CV (PDF uniquement)
                                </label>
                                <div class="cv-upload-area">
                                    <i class="fas fa-cloud-upload-alt fa-3x text-primary mb-3"></i>
                                    <input type="file" name="cvFile" class="form-control" accept=".pdf">
                                    <small class="text-muted d-block mt-2">Taille maximale: 5 MB</small>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary btn-lg px-5">
                                <i class="fas fa-save me-2"></i>Enregistrer les modifications
                            </button>
                        </form>
                    </div>
                </div>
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