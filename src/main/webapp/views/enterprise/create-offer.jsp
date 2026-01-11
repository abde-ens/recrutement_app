<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Créer une offre d'emploi</title>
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
                            <i class="fas fa-arrow-left me-1"></i>Retour au tableau de bord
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
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card shadow-lg border-0">
                    <div class="card-header text-white text-center py-4">
                        <h3 class="mb-0">
                            <i class="fas fa-plus-circle me-2"></i>Créer une nouvelle offre d'emploi
                        </h3>
                    </div>
                    <div class="card-body p-5">
                        <form action="offer" method="post">
                            <div class="mb-4">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-briefcase me-2"></i>Titre du poste
                                </label>
                                <input type="text" name="title" class="form-control form-control-lg" 
                                       required placeholder="ex: Développeur Java Senior">
                            </div>
                            
                            <div class="row">
                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-file-contract me-2"></i>Type de contrat
                                    </label>
                                    <select name="contractType" class="form-select form-select-lg">
                                        <option value="CDI">CDI (Contrat à Durée Indéterminée)</option>
                                        <option value="CDD">CDD (Contrat à Durée Déterminée)</option>
                                        <option value="Freelance">Freelance</option>
                                        <option value="Stage">Stage</option>
                                    </select>
                                </div>
                                
                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-map-marker-alt me-2"></i>Localisation
                                    </label>
                                    <input type="text" name="location" class="form-control form-control-lg" 
                                           required placeholder="ex: Casablanca, Maroc">
                                </div>
                            </div>
                            
                            <div class="mb-4">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-align-left me-2"></i>Description du poste
                                </label>
                                <textarea name="description" class="form-control" rows="8" required 
                                          placeholder="Décrivez le poste, les responsabilités, les compétences requises..."></textarea>
                                <small class="text-muted">
                                    Conseil: Soyez précis sur les compétences techniques requises pour un meilleur matching avec les candidats
                                </small>
                            </div>
                            
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-success btn-lg">
                                    <i class="fas fa-paper-plane me-2"></i>Publier l'offre
                                </button>
                                <a href="dashboard" class="btn btn-outline-secondary btn-lg">
                                    <i class="fas fa-times me-2"></i>Annuler
                                </a>
                            </div>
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