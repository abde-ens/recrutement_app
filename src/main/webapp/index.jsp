<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Plateforme de Recrutement</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container">
            <a class="navbar-brand fw-bold" href="index.jsp">
                <i class="fas fa-briefcase me-2"></i>Recrutement Pro
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <li class="nav-item">
                                <span class="nav-link text-white">
                                    <i class="fas fa-user me-1"></i>Bonjour, ${sessionScope.user.name}
                                </span>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="logout">
                                    <i class="fas fa-sign-out-alt me-1"></i>Déconnexion
                                </a>
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li class="nav-item">
                                <a class="nav-link" href="login">
                                    <i class="fas fa-sign-in-alt me-1"></i>Connexion
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link btn btn-primary text-white ms-2" href="register.jsp">
                                    <i class="fas fa-user-plus me-1"></i>Inscription
                                </a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>
        </div>
    </nav>

    <header class="hero text-center">
        <div class="container">
            <h1 class="display-3 fw-bold mb-4 fade-in">Trouvez Votre Emploi de Rêve</h1>
            <p class="lead mb-5 fade-in">Connectons les meilleurs talents avec les meilleures entreprises</p>
            <a href="${pageContext.request.contextPath}/register" class="btn btn-light btn-lg px-5 py-3 fade-in">
    				<i class="fas fa-rocket me-2"></i>Commencer Maintenant
    			</a>
        </div>
    </header>

    <div class="container mt-5 mb-5">
        <div class="row g-4">
            <div class="col-md-4">
                <div class="feature-box fade-in">
                    <i class="fas fa-user-tie"></i>
                    <h3 class="mt-3">Pour les Candidats</h3>
                    <p class="text-muted">Créez votre profil, téléchargez votre CV et obtenez les meilleures offres d'emploi adaptées à vos compétences.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="feature-box fade-in" style="animation-delay: 0.2s">
                    <i class="fas fa-building"></i>
                    <h3 class="mt-3">Pour les Entreprises</h3>
                    <p class="text-muted">Publiez vos offres d'emploi et trouvez le candidat parfait grâce à notre système de matching intelligent.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="feature-box fade-in" style="animation-delay: 0.4s">
                    <i class="fas fa-chart-line"></i>
                    <h3 class="mt-3">Matching Intelligent</h3>
                    <p class="text-muted">Notre algorithme analyse les compétences et les besoins pour créer des correspondances parfaites.</p>
                </div>
            </div>
        </div>

        <div class="row mt-5">
            <div class="col-12 text-center">
                <h2 class="mb-4">Comment ça marche ?</h2>
            </div>
            <div class="col-md-3 text-center">
                <div class="rounded-circle bg-primary text-white d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px; font-size: 2rem;">
                    <i class="fas fa-user-plus"></i>
                </div>
                <h5 class="mt-3">1. Inscrivez-vous</h5>
                <p class="text-muted">Créez votre compte gratuitement</p>
            </div>
            <div class="col-md-3 text-center">
                <div class="rounded-circle bg-success text-white d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px; font-size: 2rem;">
                    <i class="fas fa-file-alt"></i>
                </div>
                <h5 class="mt-3">2. Complétez votre profil</h5>
                <p class="text-muted">Ajoutez vos compétences et CV</p>
            </div>
            <div class="col-md-3 text-center">
                <div class="rounded-circle bg-warning text-white d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px; font-size: 2rem;">
                    <i class="fas fa-search"></i>
                </div>
                <h5 class="mt-3">3. Trouvez des offres</h5>
                <p class="text-muted">Parcourez les opportunités</p>
            </div>
            <div class="col-md-3 text-center">
                <div class="rounded-circle bg-danger text-white d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px; font-size: 2rem;">
                    <i class="fas fa-handshake"></i>
                </div>
                <h5 class="mt-3">4. Postulez</h5>
                <p class="text-muted">Candidatez en un clic</p>
            </div>
        </div>
    </div>

    <footer class="bg-dark text-white py-4 mt-5">
        <div class="container text-center">
            <p class="mb-0">&copy; 2025 Recrutement Pro. Tous droits réservés.</p>
            <p class="mb-0">
                <a href="#" class="text-white me-3"><i class="fab fa-facebook"></i></a>
                <a href="#" class="text-white me-3"><i class="fab fa-twitter"></i></a>
                <a href="#" class="text-white me-3"><i class="fab fa-linkedin"></i></a>
                <a href="#" class="text-white"><i class="fab fa-instagram"></i></a>
            </p>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
	<script>
    const contextPath = '${pageContext.request.contextPath}';
	</script>
	<script src="${pageContext.request.contextPath}/js/notification-badge.js"></script>
</body>
</html>