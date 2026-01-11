<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="fr">

        <head>
            <meta charset="UTF-8">
            <title>Entretiens à confirmer</title>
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
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a></li>
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/admin/application/pending">Candidatures</a>
                            </li>
                            <li class="nav-item"><a class="nav-link active"
                                    href="${pageContext.request.contextPath}/admin/interviews/pending">Entretiens</a>
                            </li>
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                        </ul>
                    </div>
                </div>
            </nav>

            <div class="container mt-5 mb-5">
                <h2 class="mb-4">
                    <i class="fas fa-clipboard-check me-2"></i>Entretiens proposés par les entreprises
                    <span class="badge bg-warning text-dark">${pendingInterviews.size()}</span>
                </h2>

                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i>
                    <strong>Votre rôle :</strong> Les entreprises ont défini les créneaux et liens Meet.
                    Vérifiez les informations puis confirmez pour informer automatiquement les candidats.
                </div>

                <c:if test="${param.success eq 'confirmed'}">
                    <div class="alert alert-success alert-dismissible fade show">
                        <i class="fas fa-check-circle me-2"></i>Entretien confirmé avec succès ! Le candidat a été
                        informé par notification.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <div class="row">
                    <c:choose>
                        <c:when test="${not empty pendingInterviews}">
                            <c:forEach items="${pendingInterviews}" var="interview">
                                <div class="col-md-12 mb-4">
                                    <div class="card border-warning shadow-lg">
                                        <div class="card-header bg-warning">
                                            <h5 class="mb-0">
                                                <i class="fas fa-calendar-check me-2"></i>
                                                Entretien proposé - En attente de confirmation
                                            </h5>
                                        </div>
                                        <div class="card-body">
                                            <div class="row">
                                                <!-- Informations candidat -->
                                                <div class="col-md-4">
                                                    <h6 class="text-primary">
                                                        <i class="fas fa-user me-2"></i>Candidat
                                                    </h6>
                                                    <p><strong>Nom :</strong> ${interview.application.candidate.name}
                                                    </p>
                                                    <p><strong>Email :</strong> ${interview.application.candidate.email}
                                                    </p>
                                                    <p><strong>Téléphone :</strong>
                                                        ${interview.application.candidate.phoneNumber}</p>
                                                </div>

                                                <!-- Informations entreprise -->
                                                <div class="col-md-4">
                                                    <h6 class="text-success">
                                                        <i class="fas fa-building me-2"></i>Entreprise
                                                    </h6>
                                                    <p><strong>Nom :</strong>
                                                        ${interview.application.jobOffer.enterprise.name}</p>
                                                    <p><strong>Email :</strong>
                                                        ${interview.application.jobOffer.enterprise.email}</p>
                                                    <p><strong>Poste :</strong> ${interview.application.jobOffer.title}
                                                    </p>
                                                </div>

                                                <!-- Détails entretien -->
                                                <div class="col-md-4">
                                                    <h6 class="text-danger">
                                                        <i class="fas fa-calendar-alt me-2"></i>Détails de l'entretien
                                                    </h6>
                                                    <p>
                                                        <strong><i class="fas fa-calendar me-1"></i>Date :</strong><br>
                                                        <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(
                                                            java.sql.Timestamp.valueOf(
                                                            ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getStartTime()
                                                            ) ) %>
                                                    </p>
                                                    <p>
                                                        <strong><i class="fas fa-clock me-1"></i>Horaire :</strong><br>
                                                        <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                            java.sql.Timestamp.valueOf(
                                                            ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getStartTime()
                                                            ) ) %> -
                                                            <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                                java.sql.Timestamp.valueOf(
                                                                ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getEndTime()
                                                                ) ) %>
                                                    </p>
                                                    <p>
                                                        <strong><i class="fas fa-video me-1"></i>Canal vidéo
                                                            :</strong><br>
                                                        <span class="badge bg-success">${interview.channelName}</span>
                                                        <br><small class="text-muted">Les utilisateurs rejoindront via
                                                            Agora</small>
                                                    </p>
                                                </div>
                                            </div>

                                            <c:if test="${not empty interview.notes}">
                                                <hr>
                                                <div class="alert alert-secondary">
                                                    <strong><i class="fas fa-sticky-note me-2"></i>Notes de l'entreprise
                                                        :</strong><br>
                                                    ${interview.notes}
                                                </div>
                                            </c:if>

                                            <hr>

                                            <button type="button" class="btn btn-success btn-lg w-100"
                                                data-bs-toggle="modal" data-bs-target="#confirmModal${interview.id}">
                                                <i class="fas fa-check-circle me-2"></i>Confirmer et informer le
                                                candidat
                                            </button>
                                        </div>
                                    </div>
                                </div>

                                <!-- Modal de confirmation -->
                                <div class="modal fade" id="confirmModal${interview.id}" tabindex="-1">
                                    <div class="modal-dialog">
                                        <div class="modal-content">
                                            <div class="modal-header bg-success text-white">
                                                <h5 class="modal-title">
                                                    <i class="fas fa-check-circle me-2"></i>Confirmer l'entretien
                                                </h5>
                                                <button type="button" class="btn-close btn-close-white"
                                                    data-bs-dismiss="modal"></button>
                                            </div>
                                            <form action="${pageContext.request.contextPath}/admin/interview/confirm"
                                                method="post">
                                                <div class="modal-body">
                                                    <input type="hidden" name="id" value="${interview.id}">

                                                    <div class="alert alert-info">
                                                        <i class="fas fa-info-circle me-2"></i>
                                                        En confirmant, le candidat recevra automatiquement une
                                                        notification avec tous les détails de l'entretien.
                                                    </div>

                                                    <div class="mb-3">
                                                        <label class="form-label fw-semibold">
                                                            <i class="fas fa-comment me-2"></i>Message personnalisé pour
                                                            le candidat (optionnel)
                                                        </label>
                                                        <textarea name="message" class="form-control" rows="4"
                                                            placeholder="Ex: Merci de préparer votre portfolio. Nous discuterons de vos projets précédents..."></textarea>
                                                    </div>

                                                    <div class="card">
                                                        <div class="card-header bg-light">
                                                            <strong>Aperçu de la notification envoyée :</strong>
                                                        </div>
                                                        <div class="card-body">
                                                            <p class="mb-1">🎯 Entretien confirmé pour
                                                                '${interview.application.jobOffer.title}' chez
                                                                ${interview.application.jobOffer.enterprise.name}</p>
                                                            <p class="mb-1">📅 Date : [Date de l'entretien]</p>
                                                            <p class="mb-1">⏰ Heure : [Horaire]</p>
                                                            <p class="mb-1">🎥 Canal : Agora (accès via espace
                                                                utilisateur)</p>
                                                            <p class="mb-0 text-muted"><small>+ Votre message
                                                                    personnalisé si ajouté</small></p>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="modal-footer">
                                                    <button type="button" class="btn btn-secondary"
                                                        data-bs-dismiss="modal">
                                                        <i class="fas fa-times me-2"></i>Annuler
                                                    </button>
                                                    <button type="submit" class="btn btn-success">
                                                        <i class="fas fa-paper-plane me-2"></i>Confirmer et envoyer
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
                                    <h4>Aucun entretien en attente de confirmation</h4>
                                    <p>Tous les entretiens proposés par les entreprises ont été confirmés.</p>
                                    <a href="${pageContext.request.contextPath}/admin/dashboard"
                                        class="btn btn-primary mt-3">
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