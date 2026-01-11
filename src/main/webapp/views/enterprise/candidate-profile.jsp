<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Profil du candidat</title>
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
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/enterprise/applications">
                            <i class="fas fa-arrow-left me-1"></i>Retour aux candidatures
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <div class="row">
            <div class="col-md-4">
                <div class="card shadow-sm mb-4">
                    <div class="card-body text-center">
                        <i class="fas fa-user-circle fa-5x text-primary mb-3"></i>
                        <h4>${candidate.name}</h4>
                        <p class="text-muted">${candidate.email}</p>
                        <c:if test="${not empty candidate.title}">
                            <span class="badge bg-primary">${candidate.title}</span>
                        </c:if>
                    </div>
                </div>
            </div>

            <div class="col-md-8">
                <div class="card shadow-sm mb-4">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="fas fa-info-circle me-2"></i>Informations</h5>
                    </div>
                    <div class="card-body">
                        <p><strong><i class="fas fa-envelope me-2"></i>Email:</strong> ${candidate.email}</p>
                        <p><strong><i class="fas fa-phone me-2"></i>Téléphone:</strong> ${candidate.phoneNumber}</p>
                        <p><strong><i class="fas fa-briefcase me-2"></i>Poste recherché:</strong> ${candidate.title}</p>
                    </div>
                </div>

                <div class="card shadow-sm mb-4">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="fas fa-code me-2"></i>Compétences</h5>
                    </div>
                    <div class="card-body">
                        <c:choose>
                            <c:when test="${not empty candidate.skills}">
                                <c:forEach items="${candidate.skills.split(',')}" var="skill">
                                    <span class="badge bg-primary me-1 mb-1">${skill.trim()}</span>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted">Aucune compétence renseignée</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="card shadow-sm mb-4">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="fas fa-graduation-cap me-2"></i>Diplômes</h5>
                    </div>
                    <div class="card-body">
                        <c:choose>
                            <c:when test="${not empty candidate.diplomas}">
                                <ul class="list-unstyled">
                                    <c:forEach items="${candidate.diplomas.split(',')}" var="diploma">
                                        <li><i class="fas fa-certificate me-2 text-success"></i>${diploma.trim()}</li>
                                    </c:forEach>
                                </ul>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted">Aucun diplôme renseigné</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="card shadow-sm">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="fas fa-file-pdf me-2"></i>CV</h5>
                    </div>
                    <div class="card-body">
                        <c:choose>
                            <c:when test="${not empty candidate.cvUrl}">
                                <a href="${pageContext.request.contextPath}/${candidate.cvUrl}" 
                                   target="_blank" class="btn btn-primary">
                                    <i class="fas fa-download me-2"></i>Télécharger le CV
                                </a>
                            </c:when>
                            <c:otherwise>
                                <p class="text-muted">Aucun CV disponible</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>