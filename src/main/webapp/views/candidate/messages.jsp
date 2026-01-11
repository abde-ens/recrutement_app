<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Messagerie</title>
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
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/candidate/applications">Candidatures</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/logout">Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5 mb-5">
        <div class="card shadow-lg">
            <div class="card-header bg-primary text-white">
                <h5 class="mb-0">
                    <i class="fas fa-comments me-2"></i>Conversation avec ${application.jobOffer.enterprise.name}
                </h5>
                <small>Poste : ${application.jobOffer.title}</small>
            </div>
            <div class="card-body">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    <strong>Important :</strong> Tous les messages doivent être validés par l'administration avant d'être envoyés.
                </div>

                <c:if test="${param.success eq 'sent'}">
                    <div class="alert alert-success alert-dismissible fade show">
                        <i class="fas fa-check-circle me-2"></i>Message envoyé ! En attente de validation par l'administration.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <div class="chat-container">
                    <c:forEach items="${messages}" var="msg">
                        <div class="d-flex ${msg.sender.id == sessionScope.user.id ? 'justify-content-end' : 'justify-content-start'}">
                            <div class="message-bubble ${msg.sender.id == sessionScope.user.id ? 'message-sent' : 'message-received'}">
                                <div class="mb-1">
                                    <strong>${msg.sender.name}</strong>
                                </div>
                                <div>${msg.content}</div>
                                <div class="mt-2">
                                    <small><i class="fas fa-clock me-1"></i>${msg.sentAt}</small>
                                </div>
                            </div>
                        </div>
                    </c:forEach>

                    <c:if test="${empty messages}">
                        <div class="text-center text-muted mt-5">
                            <i class="fas fa-comments fa-3x mb-3"></i>
                            <p>Aucun message pour le moment. Commencez la conversation !</p>
                        </div>
                    </c:if>
                </div>

                <hr>

                <form action="${pageContext.request.contextPath}/messages/send" method="post">
                    <input type="hidden" name="applicationId" value="${application.id}">
                    <div class="input-group">
                        <textarea name="content" class="form-control" rows="2" 
                                  placeholder="Écrivez votre message..." required></textarea>
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-paper-plane me-2"></i>Envoyer
                        </button>
                    </div>
                    <small class="text-muted">
                        <i class="fas fa-info-circle me-1"></i>Votre message sera vérifié par un administrateur avant d'être envoyé
                    </small>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Auto-scroll vers le bas
        const chatContainer = document.querySelector('.chat-container');
        if (chatContainer) {
            chatContainer.scrollTop = chatContainer.scrollHeight;
        }
    </script>
</body>
</html>