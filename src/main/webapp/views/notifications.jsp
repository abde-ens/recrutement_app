<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifications</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .notification-item {
            transition: all 0.3s ease;
            border-left: 4px solid transparent;
        }
        .notification-item.unread {
            background-color: #f0f8ff;
            border-left-color: #0d6efd;
        }
        .notification-item:hover {
            background-color: #f8f9fa;
            transform: translateX(5px);
        }
        .notification-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }
        .type-APPLICATION { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
        .type-STATUS_CHANGE { background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); }
        .type-OFFER { background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); }
        .type-SYSTEM { background: linear-gradient(135deg, #fa709a 0%, #fee140 100%); }
    </style>
</head>
<body>
    <!-- Navigation dynamique selon le rôle -->
    <c:choose>
        <c:when test="${sessionScope.user.role == 'CANDIDATE'}">
            <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
                <div class="container">
                    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/index.jsp">
                        <i class="fas fa-briefcase me-2"></i>Recrutement Pro
                    </a>
                    <div class="collapse navbar-collapse">
                        <ul class="navbar-nav ms-auto">
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/candidate/profile">Profil</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/candidate/offers">Offres</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/candidate/applications">Candidatures</a></li>
                            <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/notifications">Notifications</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                        </ul>
                    </div>
                </div>
            </nav>
        </c:when>
        <c:when test="${sessionScope.user.role == 'ENTERPRISE'}">
            <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
                <div class="container">
                    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/index.jsp">
                        <i class="fas fa-briefcase me-2"></i>Recrutement Pro
                    </a>
                    <div class="collapse navbar-collapse">
                        <ul class="navbar-nav ms-auto">
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/enterprise/dashboard">Dashboard</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/enterprise/applications">Candidatures</a></li>
                            <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/notifications">Notifications</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                        </ul>
                    </div>
                </div>
            </nav>
        </c:when>
        <c:otherwise>
            <nav class="navbar navbar-expand-lg navbar-dark bg-danger">
                <div class="container">
                    <a class="navbar-brand fw-bold" href="#">Admin Panel</a>
                    <div class="collapse navbar-collapse">
                        <ul class="navbar-nav ms-auto">
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a></li>
                            <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/notifications">Notifications</a></li>
                            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                        </ul>
                    </div>
                </div>
            </nav>
        </c:otherwise>
    </c:choose>

    <div class="container mt-5 mb-5">
        <div class="row">
            <div class="col-12">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h2>
                        <i class="fas fa-bell me-2"></i>Notifications
                        <c:if test="${unreadCount > 0}">
                            <span class="badge bg-danger">${unreadCount}</span>
                        </c:if>
                    </h2>
                    <c:if test="${unreadCount > 0}">
                        <form action="${pageContext.request.contextPath}/notifications/markallread" method="post" style="display:inline;">
                            <button type="submit" class="btn btn-outline-primary">
                                <i class="fas fa-check-double me-2"></i>Tout marquer comme lu
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>
        </div>

        <c:if test="${param.success eq 'allread'}">
            <div class="alert alert-success alert-dismissible fade show">
                <i class="fas fa-check-circle me-2"></i>Toutes les notifications ont été marquées comme lues
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row">
            <div class="col-12">
                <div class="card shadow-sm">
                    <div class="card-body p-0">
                        <c:choose>
                            <c:when test="${not empty notifications}">
                                <div class="list-group list-group-flush">
                                    <c:forEach items="${notifications}" var="notif">
                                        <div class="list-group-item notification-item ${!notif.read ? 'unread' : ''}">
                                            <div class="d-flex align-items-start">
                                                <div class="notification-icon type-${notif.type} text-white me-3 flex-shrink-0">
                                                    <c:choose>
                                                        <c:when test="${notif.type == 'APPLICATION'}">
                                                            <i class="fas fa-file-alt"></i>
                                                        </c:when>
                                                        <c:when test="${notif.type == 'STATUS_CHANGE'}">
                                                            <i class="fas fa-exchange-alt"></i>
                                                        </c:when>
                                                        <c:when test="${notif.type == 'OFFER'}">
                                                            <i class="fas fa-briefcase"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fas fa-info-circle"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div class="flex-grow-1">
                                                    <div class="d-flex justify-content-between align-items-start">
                                                        <div>
                                                            <p class="mb-1 ${!notif.read ? 'fw-bold' : ''}">${notif.message}</p>
                                                            <small class="text-muted">
                                                                <i class="fas fa-clock me-1"></i>
                                                                ${notif.createdAt}
                                                            </small>
                                                        </div>
                                                        <div class="btn-group">
                                                            <c:if test="${!notif.read}">
                                                                <form action="${pageContext.request.contextPath}/notifications/markread" method="post" style="display:inline;">
                                                                    <input type="hidden" name="id" value="${notif.id}">
                                                                    <c:if test="${not empty notif.linkUrl}">
                                                                        <input type="hidden" name="redirect" value="${notif.linkUrl}">
                                                                    </c:if>
                                                                    <button type="submit" class="btn btn-sm btn-outline-success" title="Marquer comme lu">
                                                                        <i class="fas fa-check"></i>
                                                                    </button>
                                                                </form>
                                                            </c:if>
                                                            <c:if test="${not empty notif.linkUrl}">
                                                                <a href="${pageContext.request.contextPath}${notif.linkUrl}" 
                                                                   class="btn btn-sm btn-outline-primary" title="Voir">
                                                                    <i class="fas fa-external-link-alt"></i>
                                                                </a>
                                                            </c:if>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="text-center py-5">
                                    <i class="fas fa-bell-slash fa-4x text-muted mb-3"></i>
                                    <h4>Aucune notification</h4>
                                    <p class="text-muted">Vous n'avez pas encore de notifications</p>
                                </div>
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