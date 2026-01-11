<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="com.recrutement.dao.ApplicationDAO" %>
<%@ page import="com.recrutement.dao.InterviewDAO" %>
<%@ page import="com.recrutement.model.Application" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.stream.Collectors" %>
<%
    ApplicationDAO appDAO = new ApplicationDAO();
    InterviewDAO intDAO = new InterviewDAO();
    
    // RÃ©cupÃ©rer les candidatures acceptÃ©es sans entretien planifiÃ©
    List<Application> acceptedApps = appDAO.findAll().stream()
        .filter(app -> "ACCEPTEE".equals(app.getStatus()))
        .filter(app -> intDAO.findInterviewByApplication(app.getId()) == null)
        .collect(Collectors.toList());
    
    request.setAttribute("acceptedApplications", acceptedApps);
%><!DOCTYPE html>
                                <html lang="fr">

                                <head>
                                    <meta charset="UTF-8">
                                    <title>Planifier un entretien</title>
                                    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
                                        rel="stylesheet">
                                    <link rel="stylesheet"
                                        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
                                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
                                    <script>
                                        function loadSlots(applicationId) {
                                            fetch('${pageContext.request.contextPath}/admin/slots/available?applicationId=' + applicationId)
                                                .then(response => response.json())
                                                .then(slots => {
                                                    const select = document.getElementById('slotId');
                                                    select.innerHTML = '<option value="">SÃ©lectionnez un crÃ©neau...</option>';

                                                    if (slots.length === 0) {
                                                        select.innerHTML += '<option value="" disabled>Aucun crÃ©neau disponible</option>';
                                                    } else {
                                                        slots.forEach(slot => {
                                                            const option = document.createElement('option');
                                                            option.value = slot.id;
                                                            option.textContent = `${slot.startDate} de ${slot.startTime} Ã  ${slot.endTime}`;
                                                            select.appendChild(option);
                                                        });
                                                    }
                                                })
                                                .catch(error => console.error('Erreur:', error));
                                        }
                                    </script>
                                </head>

                                <body>
                                    <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
                                        <div class="container">
                                            <a class="navbar-brand fw-bold"
                                                href="${pageContext.request.contextPath}/admin/dashboard">
                                                <i class="fas fa-shield-alt me-2"></i>Administration
                                            </a>
                                            <div class="collapse navbar-collapse">
                                                <ul class="navbar-nav ms-auto">
                                                    <li class="nav-item"><a class="nav-link"
                                                            href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a>
                                                    </li>
                                                    <li class="nav-item"><a class="nav-link active" href="#">Planifier
                                                            entretiens</a></li>
                                                    <li class="nav-item"><a class="nav-link"
                                                            href="${pageContext.request.contextPath}/logout">DÃ©connexion</a>
                                                    </li>
                                                </ul>
                                            </div>
                                        </div>
                                    </nav>

                                    <div class="container mt-5 mb-5">
                                        <h2 class="mb-4">
                                            <i class="fas fa-calendar-check me-2"></i>Planifier un entretien
                                        </h2>

                                        <div class="alert alert-info">
                                            <i class="fas fa-info-circle me-2"></i>
                                            SÃ©lectionnez une candidature acceptÃ©e et choisissez un crÃ©neau disponible de
                                            l'entreprise pour planifier l'entretien. Un canal vidÃ©o Agora sera
                                            automatiquement crÃ©Ã©.
                                        </div>

                                        <c:if test="${param.success eq 'interviewScheduled'}">
                                            <div class="alert alert-success alert-dismissible fade show">
                                                <i class="fas fa-check-circle me-2"></i>Entretien planifiÃ© avec succÃ¨s !
                                                Le candidat et l'entreprise ont Ã©tÃ© notifiÃ©s.
                                                <button type="button" class="btn-close"
                                                    data-bs-dismiss="alert"></button>
                                            </div>
                                        </c:if>

                                        <div class="row">
                                            <div class="col-md-8 mx-auto">
                                                <div class="card shadow-lg">
                                                    <div class="card-header bg-primary text-white">
                                                        <h5 class="mb-0">
                                                            <i class="fas fa-calendar-plus me-2"></i>Nouveau rendez-vous
                                                        </h5>
                                                    </div>
                                                    <div class="card-body">
                                                        <form
                                                            action="${pageContext.request.contextPath}/admin/interview/schedule"
                                                            method="post">
                                                            <div class="mb-4">
                                                                <label class="form-label fw-semibold">
                                                                    <i class="fas fa-file-alt me-2"></i>Candidature
                                                                    acceptÃ©e
                                                                </label>
                                                                <select name="applicationId"
                                                                    class="form-select form-select-lg" required
                                                                    onchange="loadSlots(this.value)">
                                                                    <option value="">SÃ©lectionnez une candidature...
                                                                    </option>
                                                                    <c:forEach items="${acceptedApplications}"
                                                                        var="app">
                                                                        <option value="${app.id}">
                                                                            ${app.candidate.name} â†’
                                                                            ${app.jobOffer.title}
                                                                            (${app.jobOffer.enterprise.name})
                                                                        </option>
                                                                    </c:forEach>
                                                                </select>
                                                                <c:if test="${empty acceptedApplications}">
                                                                    <div class="alert alert-warning mt-3">
                                                                        <i class="fas fa-exclamation-triangle me-2"></i>
                                                                        Aucune candidature acceptÃ©e sans entretien
                                                                        planifiÃ©.
                                                                    </div>
                                                                </c:if>
                                                            </div>

                                                            <div class="mb-4">
                                                                <label class="form-label fw-semibold">
                                                                    <i class="fas fa-clock me-2"></i>CrÃ©neau disponible
                                                                </label>
                                                                <select id="slotId" name="slotId"
                                                                    class="form-select form-select-lg" required>
                                                                    <option value="">SÃ©lectionnez d'abord une
                                                                        candidature...</option>
                                                                </select>
                                                            </div>



                                                            <div class="mb-4">
                                                                <label class="form-label fw-semibold">
                                                                    <i class="fas fa-sticky-note me-2"></i>Notes
                                                                    internes (optionnel)
                                                                </label>
                                                                <textarea name="notes" class="form-control" rows="3"
                                                                    placeholder="Ajoutez des notes pour cet entretien..."></textarea>
                                                            </div>

                                                            <div class="d-grid gap-2">
                                                                <button type="submit" class="btn btn-success btn-lg">
                                                                    <i class="fas fa-calendar-check me-2"></i>Planifier
                                                                    l'entretien
                                                                </button>
                                                                <a href="${pageContext.request.contextPath}/admin/dashboard"
                                                                    class="btn btn-outline-secondary btn-lg">
                                                                    <i class="fas fa-arrow-left me-2"></i>Retour au
                                                                    dashboard
                                                                </a>
                                                            </div>
                                                        </form>
                                                    </div>
                                                </div>

                                                <!-- Instructions -->
                                                <div class="card mt-4">
                                                    <div class="card-header">
                                                        <h6 class="mb-0">
                                                            <i class="fas fa-question-circle me-2"></i>Comment planifier
                                                            un entretien ?
                                                        </h6>
                                                    </div>
                                                    <div class="card-body">
                                                        <ol>
                                                            <li class="mb-2">
                                                                <strong>Attendez que l'entreprise accepte une
                                                                    candidature</strong> -
                                                                seules les candidatures acceptÃ©es apparaissent ici
                                                            </li>
                                                            <li class="mb-2">
                                                                <strong>SÃ©lectionnez la candidature</strong> -
                                                                les crÃ©neaux disponibles de l'entreprise s'afficheront
                                                                automatiquement
                                                            </li>
                                                            <li class="mb-2">
                                                                <strong>Choisissez un crÃ©neau</strong> -
                                                                parmi les disponibilitÃ©s dÃ©finies par l'entreprise
                                                            </li>
                                                            <li class="mb-2">
                                                                <strong>Planifiez</strong> -
                                                                le canal vidÃ©o Agora sera automatiquement crÃ©Ã©, et le
                                                                candidat et l'entreprise recevront une notification
                                                            </li>
                                                        </ol>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <script
                                        src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
                                </body>

                                </html>
