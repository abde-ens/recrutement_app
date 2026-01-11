package com.recrutement.service;

import com.recrutement.model.Candidate;
import com.recrutement.model.JobOffer;

import java.util.HashSet;
import java.util.Set;

public class MatchingService {

    /**
     * Calcule le score de correspondance entre un candidat et une offre
     * Score basé sur:
     * - Compétences du candidat vs mots-clés de l'offre (70%)
     * - Titre du candidat vs titre de l'offre (30%)
     */
    public int calculateMatchScore(Candidate candidate, JobOffer offer) {
        if (candidate == null || offer == null) {
            return 0;
        }

        if (candidate.getSkills() == null || candidate.getSkills().isEmpty()) {
            return 0;
        }

        int skillScore = calculateSkillMatch(candidate, offer);
        int titleScore = calculateTitleMatch(candidate, offer);

        // Pondération: 70% skills, 30% title
        int finalScore = (int) (skillScore * 0.7 + titleScore * 0.3);

        return Math.min(finalScore, 100); // Cap à 100
    }

    /**
     * Calcule le score basé sur les compétences
     */
    private int calculateSkillMatch(Candidate candidate, JobOffer offer) {
        String skills = candidate.getSkills().toLowerCase().trim();
        String offerTitle = offer.getTitle() != null ? offer.getTitle().toLowerCase() : "";
        String offerDescription = offer.getDescription() != null ? offer.getDescription().toLowerCase() : "";
        
        // Combiner titre et description pour la recherche
        String offerContent = offerTitle + " " + offerDescription;

        // Split skills by comma, semicolon, or whitespace
        String[] candidateSkills = skills.split("[,;\\s]+");
        
        int matchedSkills = 0;
        int totalSkills = 0;

        Set<String> processedSkills = new HashSet<>();

        for (String skill : candidateSkills) {
            skill = skill.trim();
            
            if (skill.isEmpty() || skill.length() < 2) {
                continue; // Skip empty or very short strings
            }

            // Avoid counting duplicates
            if (processedSkills.contains(skill)) {
                continue;
            }
            processedSkills.add(skill);
            
            totalSkills++;

            // Check if skill appears in offer content
            if (offerContent.contains(skill)) {
                matchedSkills++;
            }
        }

        if (totalSkills == 0) {
            return 0;
        }

        // Calculate percentage
        return (matchedSkills * 100) / totalSkills;
    }

    /**
     * Calcule le score basé sur le titre du candidat vs titre de l'offre
     */
    private int calculateTitleMatch(Candidate candidate, JobOffer offer) {
        if (candidate.getTitle() == null || candidate.getTitle().isEmpty() ||
            offer.getTitle() == null || offer.getTitle().isEmpty()) {
            return 0;
        }

        String candidateTitle = candidate.getTitle().toLowerCase();
        String offerTitle = offer.getTitle().toLowerCase();

        // Extract key words from both titles
        String[] candidateWords = candidateTitle.split("[\\s,;]+");
        String[] offerWords = offerTitle.split("[\\s,;]+");

        int matchedWords = 0;
        int totalWords = candidateWords.length;

        for (String candidateWord : candidateWords) {
            candidateWord = candidateWord.trim();
            
            if (candidateWord.length() < 3) {
                continue; // Skip articles, prepositions
            }

            for (String offerWord : offerWords) {
                offerWord = offerWord.trim();
                
                if (candidateWord.equals(offerWord) || 
                    candidateWord.contains(offerWord) || 
                    offerWord.contains(candidateWord)) {
                    matchedWords++;
                    break;
                }
            }
        }

        if (totalWords == 0) {
            return 0;
        }

        return (matchedWords * 100) / totalWords;
    }

    /**
     * Retourne le niveau de match sous forme de texte
     */
    public String getMatchLevel(int score) {
        if (score >= 80) {
            return "Excellent";
        } else if (score >= 60) {
            return "Très bon";
        } else if (score >= 40) {
            return "Bon";
        } else if (score >= 20) {
            return "Moyen";
        } else {
            return "Faible";
        }
    }

    /**
     * Retourne la classe CSS Bootstrap appropriée pour le score
     */
    public String getMatchBadgeClass(int score) {
        if (score >= 80) {
            return "bg-success";
        } else if (score >= 60) {
            return "bg-info";
        } else if (score >= 40) {
            return "bg-warning";
        } else {
            return "bg-secondary";
        }
    }
}