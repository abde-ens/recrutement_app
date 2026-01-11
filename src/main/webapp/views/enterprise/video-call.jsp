<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="fr">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Entretien Vidéo - Entreprise</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
            <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
            <style>
                body {
                    background: #1a1a1a;
                    color: #fff;
                    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                }

                .video-container {
                    display: flex;
                    height: 100vh;
                    position: relative;
                }

                .main-video {
                    flex: 1;
                    background: #000;
                    position: relative;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }

                .local-video {
                    position: absolute;
                    bottom: 20px;
                    right: 20px;
                    width: 250px;
                    height: 200px;
                    background: #000;
                    border: 2px solid #2196f3;
                    border-radius: 8px;
                    overflow: hidden;
                    z-index: 100;
                }

                .sidebar {
                    width: 350px;
                    background: #2d2d2d;
                    padding: 20px;
                    display: flex;
                    flex-direction: column;
                }

                .interview-info {
                    background: #3a3a3a;
                    padding: 15px;
                    border-radius: 8px;
                    margin-bottom: 20px;
                }

                .controls {
                    display: flex;
                    justify-content: center;
                    gap: 15px;
                    padding: 20px;
                    background: rgba(0, 0, 0, 0.8);
                    position: absolute;
                    bottom: 0;
                    left: 0;
                    right: 350px;
                    z-index: 50;
                }

                .control-btn {
                    width: 60px;
                    height: 60px;
                    border-radius: 50%;
                    border: none;
                    font-size: 24px;
                    cursor: pointer;
                    transition: all 0.3s;
                }

                .control-btn.mic {
                    background: #4caf50;
                    color: white;
                }

                .control-btn.mic.muted {
                    background: #f44336;
                }

                .control-btn.camera {
                    background: #2196f3;
                    color: white;
                }

                .control-btn.camera.disabled {
                    background: #f44336;
                }

                .control-btn.leave {
                    background: #f44336;
                    color: white;
                }

                .control-btn:hover {
                    transform: scale(1.1);
                }

                .status-message {
                    text-align: center;
                    font-size: 1.2em;
                    color: #aaa;
                }

                .host-badge {
                    background: #2196f3;
                    color: white;
                    padding: 5px 15px;
                    border-radius: 20px;
                    font-size: 0.9em;
                }
            </style>
        </head>

        <body>
            <div class="video-container">
                <div class="main-video">
                    <div id="remote-container">
                        <div class="status-message" id="waiting-message">
                            <i class="fas fa-user-clock fa-3x mb-3"></i>
                            <p>En attente du candidat...</p>
                        </div>
                    </div>

                    <div class="local-video">
                        <div id="local-container"></div>
                    </div>

                    <div class="controls">
                        <button class="control-btn mic" id="mic-btn" title="Microphone">
                            <i class="fas fa-microphone"></i>
                        </button>
                        <button class="control-btn camera" id="camera-btn" title="Caméra">
                            <i class="fas fa-video"></i>
                        </button>
                        <button class="control-btn leave" id="leave-btn" title="Terminer l'entretien">
                            <i class="fas fa-phone-slash"></i>
                        </button>
                    </div>
                </div>

                <div class="sidebar">
                    <div class="interview-info">
                        <h4><i class="fas fa-user-tie me-2"></i>Informations du candidat</h4>
                        <hr>
                        <p><strong>Nom:</strong><br>${interview.application.candidate.firstName}
                            ${interview.application.candidate.lastName}</p>
                        <p><strong>Email:</strong><br>${interview.application.candidate.email}</p>
                        <p><strong>Poste:</strong><br>${interview.application.jobOffer.title}</p>
                        <p><strong>Date:</strong><br>
                            <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format( java.sql.Timestamp.valueOf(
                                ((com.recrutement.model.Interview)request.getAttribute("interview")).getInterviewSlot().getStartTime()
                                ) ) %>
                        </p>
                        <p><strong>Rôle:</strong> <span class="host-badge">Hôte</span></p>
                    </div>

                    <c:if test="${not empty interview.notes}">
                        <div class="alert alert-info">
                            <strong><i class="fas fa-sticky-note me-2"></i>Notes:</strong><br>
                            <small>${interview.notes}</small>
                        </div>
                    </c:if>

                    <div class="alert alert-success">
                        <i class="fas fa-check-circle me-2"></i>
                        <small>En tant qu'hôte, vous pouvez contrôler le déroulement de l'entretien.</small>
                    </div>
                </div>
            </div>

            <!-- Agora Web SDK -->
            <script src="https://download.agora.io/sdk/release/AgoraRTC_N-4.20.0.js"></script>
            <script>
                const APP_ID = '${agoraAppId}';
                const CHANNEL = '${channelName}';
                const TOKEN = null;
                const UID = ${ agoraUid };

                let client;
                let localTracks = {
                    audioTrack: null,
                    videoTrack: null
                };
                let remoteUsers = {};

                // Initialize Agora client
                async function initializeAgora() {
                    client = AgoraRTC.createClient({ mode: 'rtc', codec: 'vp8' });

                    // Subscribe to remote users
                    client.on('user-published', handleUserPublished);
                    client.on('user-unpublished', handleUserUnpublished);
                    client.on('user-joined', (user) => {
                        console.log('User joined:', user.uid);
                    });
                    client.on('user-left', (user) => {
                        console.log('User left:', user.uid);
                        delete remoteUsers[user.uid];
                        document.getElementById('remote-container').innerHTML =
                            '<div class="status-message"><i class="fas fa-user-slash fa-3x mb-3"></i><p>Le candidat a quitté l\'appel</p></div>';
                    });

                    try {
                        // Join the channel as host
                        await client.join(APP_ID, CHANNEL, TOKEN, UID);
                        console.log('Joined channel as host');

                        // Create and publish local tracks
                        await createLocalTracks();
                        await client.publish([localTracks.audioTrack, localTracks.videoTrack]);
                        console.log('Published local tracks');

                    } catch (error) {
                        console.error('Error joining channel:', error);
                        alert('Erreur lors de la connexion à l\'appel vidéo');
                    }
                }

                // Create local audio and video tracks
                async function createLocalTracks() {
                    try {
                        localTracks.audioTrack = await AgoraRTC.createMicrophoneAudioTrack();
                        localTracks.videoTrack = await AgoraRTC.createCameraVideoTrack();
                        localTracks.videoTrack.play('local-container');
                    } catch (error) {
                        console.error('Error creating local tracks:', error);
                    }
                }

                // Handle remote user published
                async function handleUserPublished(user, mediaType) {
                    await client.subscribe(user, mediaType);
                    remoteUsers[user.uid] = user;

                    if (mediaType === 'video') {
                        document.getElementById('waiting-message').style.display = 'none';
                        const remoteContainer = document.getElementById('remote-container');
                        remoteContainer.innerHTML = '<div id="remote-stream-' + user.uid + '" style="width:100%;height:100%;"></div>';
                        user.videoTrack.play('remote-stream-' + user.uid);
                    }

                    if (mediaType === 'audio') {
                        user.audioTrack.play();
                    }
                }

                // Handle remote user unpublished
                function handleUserUnpublished(user, mediaType) {
                    if (mediaType === 'video') {
                        const remoteContainer = document.getElementById('remote-container');
                        remoteContainer.innerHTML = '<div class="status-message"><i class="fas fa-video-slash fa-3x mb-3"></i><p>Caméra désactivée</p></div>';
                    }
                }

                // Control buttons
                document.getElementById('mic-btn').addEventListener('click', async () => {
                    if (localTracks.audioTrack) {
                        const btn = document.getElementById('mic-btn');
                        if (localTracks.audioTrack.enabled) {
                            await localTracks.audioTrack.setEnabled(false);
                            btn.classList.add('muted');
                            btn.querySelector('i').classList.replace('fa-microphone', 'fa-microphone-slash');
                        } else {
                            await localTracks.audioTrack.setEnabled(true);
                            btn.classList.remove('muted');
                            btn.querySelector('i').classList.replace('fa-microphone-slash', 'fa-microphone');
                        }
                    }
                });

                document.getElementById('camera-btn').addEventListener('click', async () => {
                    if (localTracks.videoTrack) {
                        const btn = document.getElementById('camera-btn');
                        if (localTracks.videoTrack.enabled) {
                            await localTracks.videoTrack.setEnabled(false);
                            btn.classList.add('disabled');
                            btn.querySelector('i').classList.replace('fa-video', 'fa-video-slash');
                        } else {
                            await localTracks.videoTrack.setEnabled(true);
                            btn.classList.remove('disabled');
                            btn.querySelector('i').classList.replace('fa-video-slash', 'fa-video');
                        }
                    }
                });

                document.getElementById('leave-btn').addEventListener('click', async () => {
                    if (confirm('Voulez-vous vraiment terminer l\'entretien?')) {
                        await leaveCall();
                    }
                });

                async function leaveCall() {
                    // Close local tracks
                    if (localTracks.audioTrack) {
                        localTracks.audioTrack.close();
                    }
                    if (localTracks.videoTrack) {
                        localTracks.videoTrack.close();
                    }

                    // Leave the channel
                    await client.leave();
                    window.location.href = '${pageContext.request.contextPath}/enterprise/interviews';
                }

                // Initialize on page load
                window.addEventListener('load', initializeAgora);

                // Clean up on page unload
                window.addEventListener('beforeunload', async () => {
                    await leaveCall();
                });
            </script>
        </body>

        </html>