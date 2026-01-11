<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Demander les créneaux d'entretien</title>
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
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/application/pending">Candidatures</a></li>
                    <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/admin/interviews/request-slot">Demander créneaux</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/interviews/pending">Valider entretiens</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <h2 class="mb-4">
            <i class="fas fa-calendar-plus me-2"></i>Demander les créneaux d'entretien aux entreprises
            <span class="badge bg-warning text-dark">${acceptedApplications.size()}</span>
        </h2>

        <div class="alert alert-info">
            <i class="fas fa-info-circle me-2"></i>
            <strong>Workflow :</strong> Les candidatures ci-dessous ont été acceptées par les entreprises. 
            Envoyez une demande à chaque entreprise pour qu'elle définisse un créneau d'entretien avec un lien Google Meet.
        </div>

        <c:if test="${param.success eq 'requested'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Demande envoyée avec succès ! L'entreprise a été notifiée.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <c:choose>
                <c:when test="${not empty acceptedApplications}">
                    <c:forEach items="${acceptedApplications}" var="app">
                        <div class="col-md-6 mb-4">
                            <div class="card border-warning shadow-sm">
                                <div class="card-header bg-warning">
                                    <h5 class="mb-0">
                                        <i class="fas fa-handshake me-2"></i>Candidature acceptée
                                    </h5>
                                </div>
                                <div class="card-body">
                                    <div class="row">
                                        <!-- Informations candidat -->
                                        <div class="col-md-6 mb-3">
                                            <h6 class="text-primary">
                                                <i class="fas fa-user me-2"></i>Candidat
                                            </h6>
                                            <p class="mb-1"><strong>Nom :</strong> ${app.candidate.name}</p>
                                            <p class="mb-1"><strong>Email :</strong> ${app.candidate.email}</p>
                                            <p class="mb-0"><strong>Téléphone :</strong> ${app.candidate.phoneNumber}</p>
                                        </div>

                                        <!-- Informations entreprise -->
                                        <div class="col-md-6 mb-3">
                                            <h6 class="text-success">
                                                <i class="fas fa-building me-2"></i>Entreprise
                                            </h6>
                                            <p class="mb-1"><strong>Nom :</strong> ${app.jobOffer.enterprise.name}</p>
                                            <p class="mb-1"><strong>Email :</strong> ${app.jobOffer.enterprise.email}</p>
                                            <p class="mb-0"><strong>Poste :</strong> ${app.jobOffer.title}</p>
                                        </div>
                                    </div>

                                    <c:if test="${not empty app.adminNotes}">
                                        <div class="alert alert-secondary mb-3">
                                            <strong><i class="fas fa-sticky-note me-2"></i>Notes internes :</strong><br>
                                            ${app.adminNotes}
                                        </div>
                                    </c:if>

                                    <button type="button" class="btn btn-warning w-100" 
                                            data-bs-toggle="modal" 
                                            data-bs-target="#requestModal${app.id}">
                                        <i class="fas fa-paper-plane me-2"></i>Demander un créneau à l'entreprise
                                    </button>
                                </div>
                                <div class="card-footer text-muted">
                                    <small><i class="fas fa-calendar me-1"></i>Acceptée le : ${app.applicationDate}</small>
                                </div>
                            </div>
                        </div>

                        <!-- Modal pour demander le créneau -->
                        <div class="modal fade" id="requestModal${app.id}" tabindex="-1">
                            <div class="modal-dialog">
                                <div class="modal-content">
                                    <div class="modal-header bg-warning">
                                        <h5 class="modal-title">
                                            <i class="fas fa-paper-plane me-2"></i>Demander un créneau d'entretien
                                        </h5>
                                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                    </div>
                                    <form action="${pageContext.request.contextPath}/admin/interview/request-slot" method="post">
                                        <div class="modal-body">
                                            <input type="hidden" name="applicationId" value="${app.id}">
                                            
                                            <div class="alert alert-info">
                                                <strong>Destinataire :</strong> ${app.jobOffer.enterprise.name}<br>
                                                <strong>Candidat :</strong> ${app.candidate.name}<br>
                                                <strong>Poste :</strong> ${app.jobOffer.title}
                                            </div>

                                            <div class="mb-3">
                                                <label class="form-label fw-semibold">
                                                    <i class="fas fa-comment me-2"></i>Message pour l'entreprise (optionnel)
                                                </label>
                                                <textarea name="message" class="form-control" rows="4"
                                                          placeholder="Ex: Merci de définir un créneau d'entretien dans les 48h. Le candidat est disponible en matinée..."></textarea>
                                            </div>

                                            <div class="card">
                                                <div class="card-header bg-light">
                                                    <strong>Notification qui sera envoyée :</strong>
                                                </div>
                                                <div class="card-body">
                                                    <p class="mb-0 small">
                                                        📅 L'administrateur vous demande de définir un créneau d'entretien pour 
                                                        <strong>${app.candidate.name}</strong> (poste '<strong>${app.jobOffer.title}</strong>'). 
                                                        Veuillez vous rendre sur la page 'Planifier entretiens' pour définir la date, l'heure et le lien Google Meet.
                                                    </p>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="modal-footer">
                                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                                <i class="fas fa-times me-2"></i>Annuler
                                            </button>
                                            <button type="submit" class="btn btn-warning">
                                                <i class="fas fa-paper-plane me-2"></i>Envoyer la demande
                                            </button>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="col-12">
                        <div class="alert alert-success text-center">
                            <i class="fas fa-check-circle fa-3x mb-3"></i>
                            <h4>Aucune candidature acceptée en attente</h4>
                            <p>Toutes les candidatures acceptées ont déjà des créneaux définis ou sont en cours de traitement.</p>
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary mt-3">
                                <i class="fas fa-arrow-left me-2"></i>Retour au dashboard
                            </a>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>