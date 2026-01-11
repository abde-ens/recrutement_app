/**
 * Script pour afficher le nombre de notifications non lues en temps réel
 * À inclure dans toutes les pages avec navbar
 */

// Fonction pour mettre à jour le badge de notifications
function updateNotificationBadge() {
    fetch(contextPath + '/notifications/count')
        .then(response => response.json())
        .then(data => {
            const badge = document.getElementById('notification-badge');
            if (badge) {
                if (data.count > 0) {
                    badge.textContent = data.count > 99 ? '99+' : data.count;
                    badge.style.display = 'inline-block';
                } else {
                    badge.style.display = 'none';
                }
            }
        })
        .catch(error => console.error('Erreur lors de la récupération des notifications:', error));
}

// Mettre à jour au chargement de la page
document.addEventListener('DOMContentLoaded', function() {
    updateNotificationBadge();
    
    // Mettre à jour toutes les 30 secondes
    setInterval(updateNotificationBadge, 30000);
});

// Écouter les événements de stockage pour la synchronisation entre onglets
window.addEventListener('storage', function(e) {
    if (e.key === 'notification_update') {
        updateNotificationBadge();
    }
});