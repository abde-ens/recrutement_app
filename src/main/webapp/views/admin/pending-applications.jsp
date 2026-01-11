<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Candidatures à valider</title>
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
                    <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/admin/application/pending">Candidatures à valider</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-clipboard-check me-2"></i>Candidatures en attente de validation
            <span class="badge bg-warning">${pendingApplications.size()}</span>
        </h2>

        <c:if test="${param.success eq 'validated'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Candidature validée avec succès ! L'entreprise peut maintenant voir l'identité du candidat.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <c:forEach items="${pendingApplications}" var="app">
                <div class="col-md-6 mb-4">
                    <div class="card border-warning">
                        <div class="card-header bg-warning">
                            <h5 class="mb-0">
                                <i class="fas fa-briefcase me-2"></i>${app.jobOffer.title}
                            </h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <h6 class="text-primary">
                                        <i class="fas fa-user me-2"></i>Candidat
                                    </h6>
                                    <p><strong>Nom:</strong> ${app.candidate.name}</p>
                                    <p><strong>Email:</strong> ${app.candidate.email}</p>
                                    <p><strong>Téléphone:</strong> ${app.candidate.phoneNumber}</p>
                                    <p><strong>Titre:</strong> ${app.candidate.title}</p>
                                    
                                    <p><strong>Compétences:</strong></p>
                                    <c:forEach items="${app.candidate.skills.split(',')}" var="skill">
                                        <span class="badge bg-secondary me-1">${skill.trim()}</span>
                                    </c:forEach>

                                    <c:if test="${not empty app.candidate.diplomas}">
                                        <p class="mt-2"><strong>Diplômes:</strong></p>
                                        <ul class="small">
                                            <c:forEach items="${app.candidate.diplomas.split(',')}" var="diploma">
                                                <li>${diploma.trim()}</li>
                                            </c:forEach>
                                        </ul>
                                    </c:if>

                                    <c:if test="${not empty app.candidate.cvUrl}">
                                        <a href="${pageContext.request.contextPath}/${app.candidate.cvUrl}" 
                                           target="_blank" class="btn btn-sm btn-outline-primary mt-2">
                                            <i class="fas fa-file-pdf me-1"></i>Voir le CV
                                        </a>
                                    </c:if>
                                </div>

                                <div class="col-md-6">
                                    <h6 class="text-success">
                                        <i class="fas fa-building me-2"></i>Entreprise
                                    </h6>
                                    <p><strong>Nom:</strong> ${app.jobOffer.enterprise.name}</p>
                                    <p><strong>Email:</strong> ${app.jobOffer.enterprise.email}</p>
                                    <p><strong>Adresse:</strong> ${app.jobOffer.enterprise.address}</p>
                                    
                                    <hr>
                                    
                                    <p><strong>Offre:</strong> ${app.jobOffer.title}</p>
                                    <p><strong>Type:</strong> <span class="badge bg-info">${app.jobOffer.contractType}</span></p>
                                    <p><strong>Localisation:</strong> ${app.jobOffer.location}</p>
                                </div>
                            </div>

                            <c:if test="${not empty app.coverLetter}">
                                <hr>
                                <h6><i class="fas fa-envelope-open-text me-2"></i>Lettre de motivation</h6>
                                <p class="small text-muted">${app.coverLetter}</p>
                            </c:if>

                            <hr>

                            <form action="${pageContext.request.contextPath}/admin/application/validate" method="post">
                                <input type="hidden" name="id" value="${app.id}">
                                
                                <div class="mb-3">
                                    <label class="form-label"><i class="fas fa-sticky-note me-2"></i>Notes internes (optionnel)</label>
                                    <textarea name="notes" class="form-control" rows="2" 
                                              placeholder="Ajoutez des notes sur cette validation..."></textarea>
                                </div>

                                <div class="d-grid gap-2">
                                    <button type="submit" class="btn btn-success">
                                        <i class="fas fa-check-circle me-2"></i>Valider et révéler l'identité
                                    </button>
                                </div>
                            </form>
                        </div>
                        <div class="card-footer text-muted">
                            <small><i class="fas fa-calendar me-1"></i>Candidaté le: ${app.applicationDate}</small>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <c:if test="${empty pendingApplications}">
            <div class="alert alert-info text-center">
                <i class="fas fa-check-circle fa-3x mb-3"></i>
                <h4>Aucune candidature en attente de validation</h4>
                <p>Toutes les candidatures ont été traitées.</p>
            </div>
        </c:if>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>