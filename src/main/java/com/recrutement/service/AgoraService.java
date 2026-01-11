package com.recrutement.service;

import java.util.UUID;

/**
 * Service for managing Agora.io video call operations
 * Handles channel management for video interviews
 * 
 * MODE: Sans certificate (Testing mode)
 * Aucun token requis pour ce projet
 */
public class AgoraService {

    // ✅ NOUVEAU App ID du projet "recrutement-video-test"
    private static final String APP_ID = "46875dd9328643b7967148d856f9dfb1";

    // ✅ PAS de certificate = pas besoin de APP_CERTIFICATE
    // Le certificate n'est pas activé sur ce projet

    /**
     * Generate a unique channel name for an interview
     * Format: interview_{interviewId}_{uuid}
     */
    public String generateChannelName(Long interviewId) {
        String uuid = UUID.randomUUID().toString().substring(0, 8);
        String channelName = "interview_" + interviewId + "_" + uuid;
        System.out.println("📺 Generated channel name: " + channelName);
        return channelName;
    }

    /**
     * Generate RTC token for a host (enterprise)
     * 
     * ⚠️ IMPORTANT: Sans certificate, retourne NULL
     * Les tokens ne sont pas nécessaires en mode testing
     */
    public String generateHostToken(String channelName, int uid) {
        System.out.println("🔓 Mode TESTING - Pas de token nécessaire");
        System.out.println("   Channel: " + channelName);
        System.out.println("   UID (Host): " + uid);
        
        // En mode testing (sans certificate), retourner null
        return null;
    }

    /**
     * Generate RTC token for a guest (candidate)
     * 
     * ⚠️ IMPORTANT: Sans certificate, retourne NULL
     * Les tokens ne sont pas nécessaires en mode testing
     */
    public String generateGuestToken(String channelName, int uid) {
        System.out.println("🔓 Mode TESTING - Pas de token nécessaire");
        System.out.println("   Channel: " + channelName);
        System.out.println("   UID (Guest): " + uid);
        
        // En mode testing (sans certificate), retourner null
        return null;
    }

    /**
     * Generate a unique UID for a user in a channel
     * Uses hash of userId to ensure consistency
     * 
     * Important: Le même userId génère toujours le même UID
     */
    public int generateUid(Long userId) {
        // Generate a positive integer UID from userId
        // Agora requires UID to be a positive 32-bit integer
        int uid = Math.abs(userId.hashCode());
        System.out.println("🔢 Generated UID: " + uid + " for userId: " + userId);
        return uid;
    }

    /**
     * Get the Agora App ID
     */
    public String getAppId() {
        return APP_ID;
    }

    /**
     * Check if service is configured
     * En mode testing, toujours configuré si l'App ID existe
     */
    public boolean isConfigured() {
        boolean configured = APP_ID != null && !APP_ID.isEmpty();
        System.out.println("✅ Agora service configured: " + configured);
        System.out.println("   App ID: " + APP_ID);
        System.out.println("   Mode: TESTING (no certificate)");
        return configured;
    }

    /**
     * Test method to verify Agora configuration
     * Utilisé pour le débogage
     */
    public void printConfiguration() {
        System.out.println("=================================");
        System.out.println("📱 AGORA CONFIGURATION");
        System.out.println("=================================");
        System.out.println("App ID: " + APP_ID);
        System.out.println("Mode: TESTING (Sans certificate)");
        System.out.println("Token required: NO");
        System.out.println("Configured: " + isConfigured());
        System.out.println("=================================");
    }
}