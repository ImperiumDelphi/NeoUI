package com.imperium.neoui.biometrics;

import android.hardware.biometrics.BiometricPrompt;

public class NeoUIBiometricsCallback extends BiometricPrompt.AuthenticationCallback {
    
    public interface Listener {
        void onAuthenticationError(int errorCode, CharSequence errString);
        void onAuthenticationFailed();
        void onAuthenticationHelp(int helpCode, CharSequence helpString);
        void onAuthenticationSucceeded(BiometricPrompt.AuthenticationResult result);
    }
    
    private Listener mListener;
    
    public NeoUIBiometricsCallback(Listener listener) {
        this.mListener = listener;
    }
    
    @Override
    public void onAuthenticationError(int errorCode, CharSequence errString) {
        if (mListener != null) mListener.onAuthenticationError(errorCode, errString);
    }
    
    @Override
    public void onAuthenticationFailed() {
        if (mListener != null) mListener.onAuthenticationFailed();
    }
    
    @Override
    public void onAuthenticationHelp(int helpCode, CharSequence helpString) {
        if (mListener != null) mListener.onAuthenticationHelp(helpCode, helpString);
    }
    
    @Override
    public void onAuthenticationSucceeded(BiometricPrompt.AuthenticationResult result) {
        if (mListener != null) mListener.onAuthenticationSucceeded(result);
    }
}
