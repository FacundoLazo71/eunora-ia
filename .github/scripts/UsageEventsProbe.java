package probe;

import android.app.usage.UsageEvents;
import android.app.usage.UsageStatsManager;
import android.content.Context;
import android.os.Looper;
import android.os.Process;
import java.lang.reflect.Method;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/** Diagnostic only: run-as the installed app; load its unchanged production reader. */
public final class UsageEventsProbe {
    public static void main(String[] args) throws Exception {
        long start = Long.parseLong(args[0]);
        long end = Long.parseLong(args[1]);
        if (start >= end) throw new IllegalArgumentException("Empty diagnostic interval");
        Looper.prepareMainLooper();
        Class<?> threadClass = Class.forName("android.app.ActivityThread");
        Object thread = threadClass.getMethod("systemMain").invoke(null);
        Context system = (Context) threadClass.getMethod("getSystemContext").invoke(thread);
        Context app = system.createPackageContext("com.example.eunora", 0);
        if (Process.myUid() != app.getApplicationInfo().uid) {
            throw new SecurityException("Probe must run with the target app UID");
        }
        System.out.println("QUERY uid=" + Process.myUid() + " start=" + start
            + " end=" + end + " now=" + System.currentTimeMillis());

        UsageEvents events = app.getSystemService(UsageStatsManager.class).queryEvents(start, end);
        Map<Integer, Integer> counts = new TreeMap<>();
        UsageEvents.Event event = new UsageEvents.Event();
        int count = 0;
        while (events != null && events.hasNextEvent()) {
            if (++count > 50000) throw new IllegalStateException("Diagnostic event limit");
            events.getNextEvent(event);
            int type = event.getEventType();
            counts.put(type, counts.getOrDefault(type, 0) + 1);
            if (type == 1 || type == 2 || type == 23) {
                String role = "com.android.settings".equals(event.getPackageName()) ? "SETTINGS"
                    : "com.example.eunora".equals(event.getPackageName()) ? "OWN" : "OTHER";
                System.out.println("SDK type=" + type + " at=" + event.getTimeStamp()
                    + " offset=" + (event.getTimeStamp() - start) + " role=" + role);
            }
        }
        System.out.println("SDK total=" + count + " types=" + counts);

        Class<?> readerClass = Class.forName("com.example.eunora.usage.AndroidUsageReader");
        Object reader = readerClass.getConstructor(Context.class).newInstance(app);
        System.out.println("READER permission=" + readerClass.getMethod("access").invoke(reader));
        List<?> signals = (List<?>) readerClass.getMethod("read", long.class, long.class)
            .invoke(reader, start, end);
        System.out.println("READER total=" + (signals == null ? "unavailable" : signals.size()));
        if (signals != null) {
            for (Object signal : signals) {
                Class<?> signalClass = signal.getClass();
                Method at = signalClass.getMethod("getAt");
                String packageName = (String) signalClass.getMethod("getApp").invoke(signal);
                String role = "com.android.settings".equals(packageName) ? "SETTINGS"
                    : "com.example.eunora".equals(packageName) ? "OWN" : "OTHER";
                System.out.println("READER kind=" + signalClass.getMethod("getKind").invoke(signal)
                    + " at=" + at.invoke(signal) + " role=" + role);
            }
        }
        // systemMain prepares framework loopers; this diagnostic has no UI loop.
        System.exit(0);
    }
}
