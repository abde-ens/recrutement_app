<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Messagerie avec ${application.candidate.name}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .chat-container {
            height: 500px;
            overflow-y: auto;
            background: #f8f9fa;
            border-radius: 10px;
            padding: 20px;
        }
        .message-bubble {
            max-width: 70%;
            margin-bottom: 15px;
            padding: 10px 15px;
            border-radius: 15px;
            word-wrap: break-word;
        }
        .message-sent {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            margin-left: auto;
            border-bottom-right-radius: 5px;
        }
        .message-received {
            background: white;
            border-bottom-left-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .message-pending {
            opacity: 0.7;
            font-style: italic;
        }
    </style>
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
                        <a class="nav-link" href="${pageContext.request.contextPath}/enterprise/dashboard">
                            <i class="fas fa-home me-1"></i>Dashboard
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/enterprise/applications">
                            <i class="fas fa-arrow-left me-1"></i>Retour aux candidatures
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link position-relative" href="${pageContext.request.contextPath}/notifications">
                            <i class="fas fa-bell me-1"></i>Notifications
                            <span id="notification-badge" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="display:none;">0</span>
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

    <div class="container mt-5 mb-5">
        <div class="card shadow-lg">
            <div class="card-header bg-primary text-white">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h5 class="mb-0">
                            <i class="fas fa-comments me-2"></i>Conversation avec ${application.candidate.name}
                        </h5>
                        <small>Poste : ${application.jobOffer.title}</small>
                    </div>
                    <div class="text-end">
                        <small>
                            <i class="fas fa-envelope me-1"></i>${application.candidate.email}<br>
                            <i class="fas fa-phone me-1"></i>${application.candidate.phoneNumber}
                        </small>
                    </div>
                </div>
            </div>
            <div class="card-body">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>Important :</strong> Tous les messages doivent être validés par l'administration avant d'être envoyés au candidat.
                    Restez professionnel et courtois dans vos échanges.
                </div>

                <c:if test="${param.success eq 'sent'}">
                    <div class="alert alert-success alert-dismissible fade show">
                        <i class="fas fa-check-circle me-2"></i>Message envoyé ! En attente de validation par l'administration.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <c:if test="${param.error eq 'empty'}">
                    <div class="alert alert-danger alert-dismissible fade show">
                        <i class="fas fa-exclamation-circle me-2"></i>Le message ne peut pas être vide.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <div class="chat-container" id="chatContainer">
                    <c:forEach items="${messages}" var="msg">
                        <div class="d-flex ${msg.sender.id == sessionScope.user.id ? 'justify-content-end' : 'justify-content-start'}">
                            <div class="message-bubble ${msg.sender.id == sessionScope.user.id ? 'message-sent' : 'message-received'}">
                                <div class="mb-1">
                                    <strong>
                                        <i class="fas ${msg.sender.id == sessionScope.user.id ? 'fa-building' : 'fa-user'} me-1"></i>
                                        ${msg.sender.name}
                                    </strong>
                                </div>
                                <div>${msg.content}</div>
                                <div class="mt-2">
                                    <small>
                                        <i class="fas fa-clock me-1"></i>
                                        <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(
                                            java.sql.Timestamp.valueOf(
                                                ((com.recrutement.model.Message)pageContext.getAttribute("msg")).getSentAt()
                                            )
                                        ) %>
                                        <c:if test="${msg.validated}">
                                            <i class="fas fa-check-double ms-2 text-success" title="Message validé"></i>
                                        </c:if>
                                    </small>
                                </div>
                            </div>
                        </div>
                    </c:forEach>

                    <c:if test="${empty messages}">
                        <div class="text-center text-muted mt-5">
                            <i class="fas fa-comments fa-3x mb-3"></i>
                            <p>Aucun message pour le moment. Commencez la conversation avec le candidat !</p>
                        </div>
                    </c:if>
                </div>

                <hr>

                <form action="${pageContext.request.contextPath}/messages/send" method="post" id="messageForm">
                    <input type="hidden" name="applicationId" value="${application.id}">
                    
                    <div class="mb-3">
                        <label class="form-label fw-semibold">
                            <i class="fas fa-pen me-2"></i>Votre message au candidat
                        </label>
                        <textarea name="content" class="form-control" rows="4" 
                                  placeholder="Écrivez votre message ici..." required 
                                  maxlength="1000"></textarea>
                        <small class="text-muted">
                            <i class="fas fa-info-circle me-1"></i>Votre message sera vérifié par un administrateur avant d'être envoyé
                        </small>
                    </div>

                    <div class="d-grid gap-2">
                        <button type="submit" class="btn btn-primary btn-lg">
                            <i class="fas fa-paper-plane me-2"></i>Envoyer le message
                        </button>
                        <a href="${pageContext.request.contextPath}/enterprise/applications" class="btn btn-outline-secondary">
                            <i class="fas fa-arrow-left me-2"></i>Retour aux candidatures
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- Informations sur le candidat -->
        <div class="card mt-4 shadow-sm">
            <div class="card-header bg-info text-white">
                <h6 class="mb-0">
                    <i class="fas fa-user-circle me-2"></i>Informations sur le candidat
                </h6>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <p class="mb-2">
                            <strong><i class="fas fa-user me-2"></i>Nom :</strong> ${application.candidate.name}
                        </p>
                        <p class="mb-2">
                            <strong><i class="fas fa-envelope me-2"></i>Email :</strong> 
                            <a href="mailto:${application.candidate.email}">${application.candidate.email}</a>
                        </p>
                        <p class="mb-2">
                            <strong><i class="fas fa-phone me-2"></i>Téléphone :</strong> ${application.candidate.phoneNumber}
                        </p>
                    </div>
                    <div class="col-md-6">
                        <p class="mb-2">
                            <strong><i class="fas fa-briefcase me-2"></i>Titre :</strong> ${application.candidate.title}
                        </p>
                        <p class="mb-2">
                            <strong><i class="fas fa-calendar me-2"></i>Date candidature :</strong> 
                            <%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(
                                java.sql.Timestamp.valueOf(
                                    ((com.recrutement.model.Application)request.getAttribute("application")).getApplicationDate()
                                )
                            ) %>
                        </p>
                        <c:if test="${not empty application.candidate.cvUrl}">
                            <a href="${pageContext.request.contextPath}/${application.candidate.cvUrl}" 
                               target="_blank" class="btn btn-sm btn-outline-primary">
                                <i class="fas fa-file-pdf me-1"></i>Télécharger le CV
                            </a>
                        </c:if>
                    </div>
                </div>

                <c:if test="${not empty application.candidate.skills}">
                    <hr>
                    <p class="mb-2"><strong><i class="fas fa-code me-2"></i>Compétences :</strong></p>
                    <c:forEach items="${application.candidate.skills.split(',')}" var="skill">
                        <span class="badge bg-secondary me-1 mb-1">${skill.trim()}</span>
                    </c:forEach>
                </c:if>
            </div>
        </div>

        <!-- Conseils pour la messagerie -->
        <div class="card mt-4 shadow-sm">
            <div class="card-header">
                <h6 class="mb-0">
                    <i class="fas fa-lightbulb me-2"></i>Conseils pour une communication efficace
                </h6>
            </div>
            <div class="card-body">
                <ul class="mb-0">
                    <li>Restez professionnel et courtois dans tous vos échanges</li>
                    <li>Répondez rapidement aux questions du candidat</li>
                    <li>Soyez clair sur les prochaines étapes du processus de recrutement</li>
                    <li>N'hésitez pas à demander des précisions sur les compétences ou l'expérience</li>
                    <li>Utilisez cette messagerie pour coordonner les détails de l'entretien</li>
                </ul>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const contextPath = '${pageContext.request.contextPath}';
        
        // Auto-scroll vers le bas de la conversation
        const chatContainer = document.getElementById('chatContainer');
        if (chatContainer) {
            chatContainer.scrollTop = chatContainer.scrollHeight;
        }

        // Confirmation avant envoi
        document.getElementById('messageForm').addEventListener('submit', function(e) {
            const textarea = this.querySelector('textarea[name="content"]');
            if (textarea.value.trim().length === 0) {
                e.preventDefault();
                alert('Le message ne peut pas être vide.');
                return false;
            }
            
            // Message de confirmation
            if (!confirm('Votre message sera envoyé à l\'administration pour validation avant d\'être transmis au candidat. Continuer ?')) {
                e.preventDefault();
                return false;
            }
        });

        // Auto-refresh toutes les 30 secondes pour voir les nouveaux messages validés
        setInterval(function() {
            location.reload();
        }, 30000);
    </script>
    <script src="${pageContext.request.contextPath}/js/notification-badge.js"></script>
</body>
</html>