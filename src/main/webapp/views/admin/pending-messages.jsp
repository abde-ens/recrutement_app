<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Messages à valider</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
        <div class="container">
            <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="fas fa-shield-alt me-2"></i>Administration
            </a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/admin/messages/pending">Messages</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-envelope me-2"></i>Messages en attente de validation
            <span class="badge bg-warning text-dark">${pendingMessages.size()}</span>
        </h2>

        <div class="alert alert-info">
            <i class="fas fa-info-circle me-2"></i>
            Vérifiez le contenu des messages avant de les valider. Les messages inappropriés ou non professionnels doivent être rejetés.
        </div>

        <c:if test="${param.success eq 'approved'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Message approuvé et envoyé !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <c:forEach items="${pendingMessages}" var="msg">
                <div class="col-md-6 mb-4">
                    <div class="card border-warning shadow-sm">
                        <div class="card-header bg-warning">
                            <h6 class="mb-0">
                                <i class="fas fa-user me-2"></i>${msg.sender.name} 
                                <i class="fas fa-arrow-right mx-2"></i>
                                ${msg.receiver.name}
                            </h6>
                            <small class="text-muted">
                                Poste : ${msg.application.jobOffer.title} - 
                                Entreprise : ${msg.application.jobOffer.enterprise.name}
                            </small>
                        </div>
                        <div class="card-body">
                            <div class="alert alert-light">
                                <strong>Message :</strong><br>
                                ${msg.content}
                            </div>

                            <hr>

                            <div class="d-flex justify-content-between align-items-center">
                                <small class="text-muted">
                                    <i class="fas fa-clock me-1"></i>${msg.sentAt}
                                </small>
                                <div>
                                    <form action="${pageContext.request.contextPath}/admin/messages/validate" method="post" style="display:inline;">
                                        <input type="hidden" name="id" value="${msg.id}">
                                        <input type="hidden" name="action" value="approve">
                                        <button type="submit" class="btn btn-success btn-sm">
                                            <i class="fas fa-check me-1"></i>Approuver
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/messages/validate" method="post" style="display:inline;">
                                        <input type="hidden" name="id" value="${msg.id}">
                                        <input type="hidden" name="action" value="reject">
                                        <button type="submit" class="btn btn-danger btn-sm" 
                                                onclick="return confirm('Êtes-vous sûr de vouloir rejeter ce message ?')">
                                            <i class="fas fa-times me-1"></i>Rejeter
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <c:if test="${empty pendingMessages}">
            <div class="alert alert-success text-center">
                <i class="fas fa-check-circle fa-3x mb-3"></i>
                <h4>Aucun message en attente</h4>
                <p>Tous les messages ont été traités.</p>
            </div>
        </c:if>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>