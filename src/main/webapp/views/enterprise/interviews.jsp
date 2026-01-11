<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="fr">

        <head>
            <meta charset="UTF-8">
            <title>Entretiens Planifiés</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
            <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
            <script>
                function getMinutesUntil(startTime) {
                    const now = new Date();
                    const start = new Date(startTime);
                    return Math.floor((start - now) / 60000);
                }

                function updateInterviewButtons() {
                    document.querySelectorAll('[data-interview-time]').forEach(function (btn) {
                        const interviewId = btn.dataset.interviewId;
                        const startTime = btn.dataset.interviewTime;
                        const minutes = getMinutesUntil(startTime);
                        const countdownSpan = document.getElementById('countdown-' + interviewId);

                        if (minutes <= 15 && minutes >= -120) {
                            btn.disabled = false;
                            if (countdownSpan) countdownSpan.style.display = 'none';
                        } else if (minutes > 15) {
                            const hours = Math.floor(minutes / 60);
                            const mins = minutes % 60;
                            if (countdownSpan) {
                                countdownSpan.textContent = ' (Disponible dans ' + hours + 'h ' + mins + 'min)';
                                countdownSpan.style.display = 'inline';
                            }
                        }
                    });
                }

                setInterval(updateInterviewButtons, 60000);
                window.addEventListener('load', updateInterviewButtons);
            </script>
        </head>

        <body>
            <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
                <div class="container">
                    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/index.jsp">
                        <i class="fas fa-briefcase me-2"></i>Recrutement Pro
                    </a>
                    <div class="collapse navbar-collapse">
                        <ul class="navbar-nav ms-auto">
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/enterprise/dashboard">Tableau de bord</a>
                            </li>
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/enterprise/offers">Mes offres</a></li>
                            <li class="nav-item"><a class="nav-link active"
                                    href="${pageContext.request.contextPath}/enterprise/interviews">Entretiens</a></li>
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/notifications">Notifications</a></li>
                            <li class="nav-item"><a class="nav-link"
                                    href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                        </ul>
                    </div>
                </div>
            </nav>

            <div class="container mt-5 mb-5">
                <h2 class="mb-4">
                    <i class="fas fa-calendar-check me-2"></i>Entretiens Planifiés
                </h2>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger alert-dismissible fade show">
                        <c:choose>
                            <c:when test="${error == 'tooEarly'}">
                                Vous ne pouvez rejoindre l'entretien que 15 minutes avant l'heure prévue.
                                (Temps restant: ${minutesRemaining} minutes)
                            </c:when>
                            <c:when test="${error == 'expired'}">Cet entretien est expiré.</c:when>
                            <c:when test="${error == 'notfound'}">Entretien introuvable.</c:when>
                            <c:when test="${error == 'unauthorized'}">Accès non autorisé.</c:when>
                            <c:otherwise>Une erreur s'est produite.</c:otherwise>
                        </c:choose>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <div class="row">
                    <c:choose>
                        <c:when test="${not empty interviews}">
                            <c:forEach items="${interviews}" var="interview">
                                <div class="col-md-6 mb-4">
                                    <div class="card border-success shadow-sm">
                                        <div class="card-header bg-success text-white">
                                            <h5 class="mb-0">
                                                <i class="fas fa-user-tie me-2"></i>
                                                ${interview.application.candidate.name}
                                            </h5>
                                            <small>Offre: ${interview.application.jobOffer.title}</small>
                                        </div>
                                        <div class="card-body">
                                            <div class="row">
                                                <div class="col-md-6">
                                                    <p class="mb-2">
                                                        <strong><i class="fas fa-calendar me-2"></i>Date :</strong><br>
                                                        <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(
                                                            java.sql.Timestamp.valueOf(
                                                            ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getStartTime()
                                                            ) ) %>
                                                    </p>
                                                </div>
                                                <div class="col-md-6">
                                                    <p class="mb-2">
                                                        <strong><i class="fas fa-clock me-2"></i>Horaire :</strong><br>
                                                        <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                            java.sql.Timestamp.valueOf(
                                                            ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getStartTime()
                                                            ) ) %> -
                                                            <%= new java.text.SimpleDateFormat("HH:mm").format(
                                                                java.sql.Timestamp.valueOf(
                                                                ((com.recrutement.model.Interview)pageContext.getAttribute("interview")).getInterviewSlot().getEndTime()
                                                                ) ) %>
                                                    </p>
                                                </div>
                                            </div>

                                            <hr>

                                            <div class="alert alert-info mb-3">
                                                <strong><i class="fas fa-envelope me-2"></i>Contact :</strong>
                                                ${interview.application.candidate.email}
                                            </div>

                                            <c:if test="${not empty interview.notes}">
                                                <div class="alert alert-secondary">
                                                    <strong><i class="fas fa-sticky-note me-2"></i>Notes :</strong><br>
                                                    ${interview.notes}
                                                </div>
                                            </c:if>

                                            <c:choose>
                                                <c:when test="${interview.status == 'SCHEDULED'}">
                                                    <div class="d-grid gap-2">
                                                        <% com.recrutement.model.Interview
                                                            iv=(com.recrutement.model.Interview)pageContext.getAttribute("interview");
                                                            String startTimeStr=new
                                                            java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss").format(
                                                            java.sql.Timestamp.valueOf(iv.getInterviewSlot().getStartTime())
                                                            ); %>
                                                            <button class="btn btn-primary"
                                                                data-interview-id="${interview.id}"
                                                                data-interview-time="<%= startTimeStr %>"
                                                                onclick="window.location.href='${pageContext.request.contextPath}/enterprise/interview/join?id=${interview.id}'"
                                                                disabled>
                                                                <i class="fas fa-video me-2"></i>Démarrer l'entretien
                                                            </button>
                                                            <span id="countdown-${interview.id}"
                                                                class="text-muted"></span>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="alert alert-info">
                                                        <i class="fas fa-info-circle me-2"></i>
                                                        Statut: <span
                                                            class="badge bg-secondary">${interview.status}</span>
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="col-12">
                                <div class="alert alert-info text-center">
                                    <i class="fas fa-calendar-times fa-3x mb-3"></i>
                                    <h4>Aucun entretien planifié</h4>
                                    <p>Vos entretiens apparaîtront ici une fois qu'ils seront confirmés par
                                        l'administration.</p>
                                    <a href="${pageContext.request.contextPath}/enterprise/dashboard"
                                        class="btn btn-primary mt-3">
                                        <i class="fas fa-arrow-left me-2"></i>Retour au tableau de bord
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