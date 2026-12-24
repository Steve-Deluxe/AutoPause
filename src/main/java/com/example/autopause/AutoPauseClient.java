package com.example.autopause;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.PauseScreen;

public final class AutoPauseClient implements ClientModInitializer {
    private static final int DELAY_TICKS = 20; // About one second.

    private Object lastLevel;
    private int ticksRemaining = -1;

    @Override
    public void onInitializeClient() {
        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            if (client.level == null || client.player == null) {
                lastLevel = null;
                ticksRemaining = -1;
                return;
            }

            if (client.level != lastLevel) {
                lastLevel = client.level;
                ticksRemaining = DELAY_TICKS;
            }

            if (ticksRemaining > 0) {
                ticksRemaining--;
            }

            if (ticksRemaining == 0 && client.gui.screen() == null) {
                client.setScreenAndShow(new PauseScreen(true));
                ticksRemaining = -1;
            }
        });
    }
}
