package com.apartment.util;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class RateLimiter {
    private final int maxRequests;
    private final Duration window;
    private final Map<String, Deque<Instant>> hits = new ConcurrentHashMap<>();

    public RateLimiter(int maxRequests, Duration window) {
        this.maxRequests = maxRequests;
        this.window = window;
    }

    public synchronized boolean allow(String key) {
        Instant now = Instant.now();
        Deque<Instant> queue = hits.computeIfAbsent(key, ignored -> new ArrayDeque<>());
        while (!queue.isEmpty() && queue.peekFirst().plus(window).isBefore(now)) {
            queue.removeFirst();
        }
        if (queue.size() >= maxRequests) {
            return false;
        }
        queue.addLast(now);
        return true;
    }
}
