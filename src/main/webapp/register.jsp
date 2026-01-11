<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inscription - Recrutement Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script>
        function toggleFields() {
            var type = document.getElementById("type").value;
            var enterpriseFields = document.getElementById("enterpriseFields");
            if (type === "ENTERPRISE") {
                enterpriseFields.style.display = "block";
            } else {
                enterpriseFields.style.display = "none";
            }
        }
    </script>
</head>
<body class="bg-light">

    <div class="container mt-5 mb-5">
        <div class="row justify-content-center">
            <div class="col-md-7">
                <div class="card shadow-lg border-0">
                    <div class="card-body p-5">
                        <div class="text-center mb-4">
                            <i class="fas fa-user-plus fa-3x text-primary mb-3"></i>
                            <h3 class="fw-bold">Inscription</h3>
                            <p class="text-muted">Créez votre compte gratuitement</p>
                        </div>

                        <c:if test="${not empty requestScope.error}">
                            <div class="alert alert-danger">
                                <i class="fas fa-exclamation-circle me-2"></i>${requestScope.error}
                            </div>
                        </c:if>

                        <form action="register" method="post">
                            <div class="mb-4">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-users me-2"></i>Type de compte
                                </label>
                                <select name="type" id="type" class="form-select form-select-lg" onchange="toggleFields()">
                                    <option value="CANDIDATE">Candidat</option>
                                    <option value="ENTERPRISE">Entreprise</option>
                                </select>
                            </div>

                            <div class="row">
                                <div class="col-md-12 mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-id-card me-2"></i>Nom complet / Nom de l'entreprise
                                    </label>
                                    <input type="text" name="name" class="form-control form-control-lg" required placeholder="Entrez votre nom">
                                </div>
                            </div>

                            <div class="row">
                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-envelope me-2"></i>Email
                                    </label>
                                    <input type="email" name="email" class="form-control form-control-lg" required placeholder="votre@email.com">
                                </div>

                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-phone me-2"></i>Téléphone
                                    </label>
                                    <input type="text" name="phone" class="form-control form-control-lg" placeholder="+212 6XX XXX XXX">
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-semibold">
                                    <i class="fas fa-lock me-2"></i>Mot de passe
                                </label>
                                <input type="password" name="password" class="form-control form-control-lg" required placeholder="Minimum 8 caractères">
                            </div>

                            <div id="enterpriseFields" style="display: none;">
                                <div class="mb-4">
                                    <label class="form-label fw-semibold">
                                        <i class="fas fa-map-marker-alt me-2"></i>Adresse
                                    </label>
                                    <input type="text" name="address" class="form-control form-control-lg" placeholder="Adresse de l'entreprise">
                                </div>
                            </div>

                            <button type="submit" class="btn btn-success btn-lg w-100 mb-3">
                                <i class="fas fa-check-circle me-2"></i>S'inscrire
                            </button>
                        </form>
                        
                        <div class="text-center mt-4">
                            <p class="text-muted">Vous avez déjà un compte ?</p>
                            <a href="login" class="btn btn-outline-primary">
                                <i class="fas fa-sign-in-alt me-2"></i>Se connecter
                            </a>
                        </div>
                    </div>
                </div>
                
                <div class="text-center mt-4">
                    <a href="index.jsp" class="text-decoration-none">
                        <i class="fas fa-arrow-left me-2"></i>Retour à l'accueil
                    </a>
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