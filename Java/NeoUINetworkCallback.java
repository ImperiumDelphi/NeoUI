package com.imperium.neoui.internet;

import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;

/**
 * NetworkCallback é classe Java (não interface) — TJavaLocal não pode estendê-la.
 * Este helper expõe um Listener (interface) implementável no Delphi.
 */
public class NeoUINetworkCallback extends ConnectivityManager.NetworkCallback {

    public interface Listener {
        void onAvailable(Network network);
        void onLost(Network network);
        void onUnavailable();
        void onCapabilitiesChanged(Network network, NetworkCapabilities networkCapabilities);
        void onBlockedStatusChanged(Network network, boolean blocked);
    }

    private final Listener mListener;

    public NeoUINetworkCallback(Listener listener) {
        this.mListener = listener;
    }

    @Override
    public void onAvailable(Network network) {
        if (mListener != null) mListener.onAvailable(network);
    }

    @Override
    public void onLost(Network network) {
        if (mListener != null) mListener.onLost(network);
    }

    @Override
    public void onUnavailable() {
        if (mListener != null) mListener.onUnavailable();
    }

    @Override
    public void onCapabilitiesChanged(Network network, NetworkCapabilities networkCapabilities) {
        if (mListener != null) mListener.onCapabilitiesChanged(network, networkCapabilities);
    }

    @Override
    public void onBlockedStatusChanged(Network network, boolean blocked) {
        if (mListener != null) mListener.onBlockedStatusChanged(network, blocked);
    }
}
