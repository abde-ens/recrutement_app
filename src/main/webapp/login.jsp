<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion Recrutement Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">


</head>
<body class="bg-light">
<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-5">
            <div class="card shadow-lg border-0">
                <div class="card-body p-5">
                    <div class="text-center mb-4">
                        <i class="fas fa-briefcase fa-3x text-primary mb-3"></i>
                        <h3 class="fw-bold">Connexion</h3>
                        <p class="text-muted">Accédez à votre espace personnel</p>
                    </div>

                    <c:if test="${not empty requestScope.error}">
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-circle me-2"></i>${requestScope.error}
                        </div>
                    </c:if>

                    <c:if test="${param.registered}">
                        <div class="alert alert-success">
                            <i class="fas fa-check-circle me-2"></i>Inscription réussie. Veuillez vous connecter.
                        </div>
                    </c:if>
					<c:if test="${param.pending}">
    						<div class="alert alert-info">
        						<i class="fas fa-clock me-2"></i>Votre demande d'inscription a été envoyée. 
       							 Un administrateur doit l'approuver avant que vous puissiez vous connecter.
    						</div>
					</c:if>
                    <form action="login" method="post">
                        <div class="mb-4">
                            <label class="form-label fw-semibold">
                                <i class="fas fa-envelope me-2"></i>Email
                            </label>
                            <input type="email" name="email" class="form-control form-control-lg" required placeholder="votre@email.com">
                        </div>
                        <div class="mb-4">
                            <label class="form-label fw-semibold">
                                <i class="fas fa-lock me-2"></i>Mot de passe
                            </label>
                            <input type="password" name="password" class="form-control form-control-lg" required placeholder="••••••••">
                        </div>
                        <button type="submit" class="btn btn-primary btn-lg w-100 mb-3">
                            <i class="fas fa-sign-in-alt me-2"></i>Se connecter
                        </button>
                    </form>
                    
                    <div class="text-center mt-4">
                        <p class="text-muted">Pas encore de compte ?</p>
                        <a href="register.jsp" class="btn btn-outline-primary">
                            <i class="fas fa-user-plus me-2"></i>Créer un compte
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
