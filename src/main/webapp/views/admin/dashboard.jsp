<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="com.recrutement.dao.RegistrationRequestDAO" %>
<%
    RegistrationRequestDAO regDAO = new RegistrationRequestDAO();
    long pendingCount = regDAO.countPending();
    request.setAttribute("pendingRegistrations", regDAO.findPending());
    request.setAttribute("pendingCount", pendingCount);
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - Administrateur</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
        <div class="container-fluid">
            <a class="navbar-brand fw-bold" href="#">
                <i class="fas fa-shield-alt me-2"></i>Administration - Recrutement Pro
            </a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <span class="nav-link text-white">
                            <i class="fas fa-user-shield me-1"></i>Administrateur
                        </span>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link position-relative" href="${pageContext.request.contextPath}/notifications">
                            <i class="fas fa-bell me-1"></i>Notifications
                            <span id="notification-badge" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-warning" style="display:none;">
                                0
                            </span>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/logout">
                            <i class="fas fa-sign-out-alt me-1"></i>Déconnexion
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container-fluid mt-4 mb-5">
        <div class="row">
            <div class="col-12">
                <h2 class="mb-4">
                    <i class="fas fa-tachometer-alt me-2"></i>Tableau de bord Administrateur
                </h2>
            </div>
        </div>

        <!-- Alerts -->
        <c:if test="${param.success eq 'approved'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Inscription approuvée avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.success eq 'rejected'}">
            <div class="alert alert-info alert-dismissible fade show">
                <i class="fas fa-info-circle me-2"></i>Inscription refusée.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:if test="${param.success eq 'userDeleted'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Utilisateur supprimé avec succès !
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Demandes d'inscription en attente -->
        <c:if test="${pendingCount > 0}">
            <div class="alert alert-warning">
                <h5><i class="fas fa-exclamation-triangle me-2"></i>${pendingCount} demande(s) d'inscription en attente</h5>
                <hr>
                <div class="table-responsive">
                    <table class="table table-sm">
                        <thead>
                            <tr>
                                <th>Nom</th>
                                <th>Email</th>
                                <th>Type</th>
                                <th>Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${pendingRegistrations}" var="reg">
                                <tr>
                                    <td>${reg.name}</td>
                                    <td>${reg.email}</td>
                                    <td><span class="badge bg-info">${reg.accountType}</span></td>
                                    <td><small>${reg.requestedAt}</small></td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/admin/registration/approve" method="post" style="display:inline;">
                                            <input type="hidden" name="id" value="${reg.id}">
                                            <button type="submit" class="btn btn-sm btn-success">
                                                <i class="fas fa-check"></i> Approuver
                                            </button>
                                        </form>
                                        <form action="${pageContext.request.contextPath}/admin/registration/reject" method="post" style="display:inline;">
                                            <input type="hidden" name="id" value="${reg.id}">
                                            <button type="submit" class="btn btn-sm btn-danger">
                                                <i class="fas fa-times"></i> Refuser
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:if>

        <!-- Statistics Cards avec navigation -->
        <div class="row mb-4">
            <div class="col-md-3 mb-3">
                <a href="${pageContext.request.contextPath}/admin/enterprises" class="text-decoration-none">
                    <div class="stat-card" style="cursor: pointer;">
                        <h3><i class="fas fa-building me-2"></i>${enterprises.size()}</h3>
                        <p>Entreprises inscrites</p>
                    </div>
                </a>
            </div>
            <div class="col-md-3 mb-3">
                <a href="${pageContext.request.contextPath}/admin/candidates" class="text-decoration-none">
                    <div class="stat-card" style="background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); cursor: pointer;">
                        <h3><i class="fas fa-users me-2"></i>${candidates.size()}</h3>
                        <p>Candidats inscrits</p>
                    </div>
                </a>
            </div>
            <div class="col-md-3 mb-3">
                <a href="${pageContext.request.contextPath}/admin/offers" class="text-decoration-none">
                    <div class="stat-card" style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); cursor: pointer;">
                        <h3><i class="fas fa-briefcase me-2"></i>${offers.size()}</h3>
                        <p>Offres publiées</p>
                    </div>
                </a>
            </div>
            <div class="col-md-3 mb-3">
                <a href="${pageContext.request.contextPath}/admin/applications" class="text-decoration-none">
                    <div class="stat-card" style="background: linear-gradient(135deg, #fa709a 0%, #fee140 100%); cursor: pointer;">
                        <h3><i class="fas fa-file-alt me-2"></i>${applications.size()}</h3>
                        <p>Candidatures totales</p>
                    </div>
                </a>
            </div>
        </div>

        <div class="card shadow-sm">
            <div class="card-body text-center py-5">
                <i class="fas fa-mouse-pointer fa-4x text-primary mb-3"></i>
                <h4>Cliquez sur une carte ci-dessus pour voir les détails</h4>
                <p class="text-muted">Chaque carte vous redirigera vers la liste correspondante</p>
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