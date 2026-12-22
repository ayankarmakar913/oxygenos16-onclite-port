package org.onclite.oos16fixes;

import android.content.Context;
import android.content.Intent;
import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XC_MethodReplacement;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

public final class HookEntry implements IXposedHookLoadPackage {
    private static final String PKG_BATTERY = "com.oplus.battery";
    private static final String PKG_SYSTEMUI = "com.android.systemui";
    private static final String PKG_UXDESIGN = "com.oplus.uxdesign";
    private static final String PKG_LAUNCHER = "com.android.launcher";
    private static final String ACTION_BATTERY_CHANGED = "android.intent.action.BATTERY_CHANGED";
    private static final int BATTERY_STATUS_CHARGING = 2;

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) {
        if (PKG_BATTERY.equals(lpparam.packageName)) {
            hookBatteryPopup(lpparam.classLoader);
        } else if (PKG_SYSTEMUI.equals(lpparam.packageName)) {
            hookSystemUiCharging(lpparam.classLoader);
        } else if (PKG_UXDESIGN.equals(lpparam.packageName)) {
            hookUxDesign(lpparam.classLoader);
        } else if (PKG_LAUNCHER.equals(lpparam.packageName)) {
            hookLauncherClearAll(lpparam.classLoader);
        }
    }

    private void hookBatteryPopup(ClassLoader cl) {
        try {
            XposedHelpers.findAndHookMethod(
                    "o7.j",
                    cl,
                    "M0",
                    XC_MethodReplacement.DO_NOTHING
            );
            XposedBridge.log("[onclite-oos16] Hooked com.oplus.battery o7.j.M0() -> no-op");
        } catch (Throwable t) {
            XposedBridge.log("[onclite-oos16] Failed to hook o7.j.M0(): " + t);
        }
    }

    private void hookSystemUiCharging(ClassLoader cl) {
        // 1. Oplus status bar battery pipeline (StatBatteryMeterView -> ChargeStateModel)
        try {
            XposedHelpers.findAndHookMethod(
                    "com.android.systemui.common.charge.OplusAddBatteryStatus",
                    cl,
                    "updateIntent",
                    int.class,
                    Intent.class,
                    new XC_MethodHook() {
                        @Override
                        protected void afterHookedMethod(MethodHookParam param) {
                            try {
                                int plugged = XposedHelpers.getIntField(param.thisObject, "plugged");
                                int status = XposedHelpers.getIntField(param.thisObject, "status");
                                if (plugged != 0 && status == BATTERY_STATUS_CHARGING) {
                                    XposedHelpers.setBooleanField(param.thisObject, "batteryCharging", true);
                                }
                            } catch (Throwable t) {
                                XposedBridge.log("[onclite-oos16] OplusAddBatteryStatus.updateIntent error: " + t);
                            }
                        }
                    }
            );
            XposedBridge.log("[onclite-oos16] Hooked OplusAddBatteryStatus.updateIntent()");
        } catch (Throwable t) {
            // Ignore secondary classloaders without SystemUI classes
            if (!(t instanceof XposedHelpers.ClassNotFoundError)) {
                XposedBridge.log("[onclite-oos16] Failed to hook OplusAddBatteryStatus: " + t);
            }
        }

        // 2. Fallback safety hook on OplusAddBatteryStatus.getBatteryCharging()
        try {
            XposedHelpers.findAndHookMethod(
                    "com.android.systemui.common.charge.OplusAddBatteryStatus",
                    cl,
                    "getBatteryCharging",
                    new XC_MethodHook() {
                        @Override
                        protected void afterHookedMethod(MethodHookParam param) {
                            try {
                                Boolean res = (Boolean) param.getResult();
                                if (res == null || !res) {
                                    int plugged = XposedHelpers.getIntField(param.thisObject, "plugged");
                                    int status = XposedHelpers.getIntField(param.thisObject, "status");
                                    if (plugged != 0 && status == BATTERY_STATUS_CHARGING) {
                                        param.setResult(Boolean.TRUE);
                                    }
                                }
                            } catch (Throwable ignored) {
                            }
                        }
                    }
            );
            XposedBridge.log("[onclite-oos16] Hooked OplusAddBatteryStatus.getBatteryCharging()");
        } catch (Throwable ignored) {
        }

        // 3. AOSP BatteryControllerImpl (keeps mCharging=true for legacy callbacks)
        try {
            XposedHelpers.findAndHookMethod(
                    "com.android.systemui.statusbar.policy.BatteryControllerImpl",
                    cl,
                    "onReceive",
                    Context.class,
                    Intent.class,
                    new XC_MethodHook() {
                        @Override
                        protected void afterHookedMethod(MethodHookParam param) {
                            try {
                                if (param.args == null || param.args.length < 2) {
                                    return;
                                }
                                if (!(param.args[1] instanceof Intent)) {
                                    return;
                                }
                                Intent intent = (Intent) param.args[1];
                                if (!ACTION_BATTERY_CHANGED.equals(intent.getAction())) {
                                    return;
                                }
                                int status = intent.getIntExtra("status", -1);
                                boolean pluggedIn = XposedHelpers.getBooleanField(param.thisObject, "mPluggedIn");
                                if (pluggedIn && status == BATTERY_STATUS_CHARGING) {
                                    boolean charging = XposedHelpers.getBooleanField(param.thisObject, "mCharging");
                                    if (!charging) {
                                        XposedHelpers.setBooleanField(param.thisObject, "mCharging", true);
                                        XposedHelpers.callMethod(param.thisObject, "fireBatteryLevelChanged");
                                    }
                                }
                            } catch (Throwable t) {
                                XposedBridge.log("[onclite-oos16] BatteryControllerImpl hook error: " + t);
                            }
                        }
                    }
            );
            XposedBridge.log("[onclite-oos16] Hooked BatteryControllerImpl.onReceive()");
        } catch (Throwable t) {
            if (!(t instanceof XposedHelpers.ClassNotFoundError)) {
                XposedBridge.log("[onclite-oos16] Failed to hook BatteryControllerImpl: " + t);
            }
        }
    }

    private void hookUxDesign(ClassLoader cl) {
        try {
            Class<?> cls = cl.loadClass("androidx.appcompat.app.i");
            java.lang.reflect.Method m = cls.getDeclaredMethod("a", Object.class);
            if (!java.lang.reflect.Modifier.isStatic(m.getModifiers()) || m.getReturnType() != Void.TYPE) {
                XposedBridge.log("[onclite-oos16] Skipping UXDesign androidx.appcompat.app.i.a(Object): unexpected signature " + m);
                return;
            }
            XposedHelpers.findAndHookMethod(
                    "androidx.appcompat.app.i",
                    cl,
                    "a",
                    Object.class,
                    XC_MethodReplacement.DO_NOTHING
            );
            XposedBridge.log("[onclite-oos16] Hooked com.oplus.uxdesign androidx.appcompat.app.i.a(Object) -> no-op");
        } catch (Throwable t) {
            if (!(t instanceof ClassNotFoundException) && !(t instanceof XposedHelpers.ClassNotFoundError)) {
                XposedBridge.log("[onclite-oos16] Failed to hook UXDesign androidx.appcompat.app.i.a(Object): " + t);
            }
        }
    }

    private void hookLauncherClearAll(final ClassLoader cl) {
        // 1. Bypass missing com.oplus.athena check in OplusClearAllPanelView onClick
        try {
            XposedHelpers.findAndHookMethod(
                    "com.android.launcher3.util.OplusMBAStartActivityHelper",
                    cl,
                    "checkAppAvailable",
                    Context.class,
                    String.class,
                    new XC_MethodHook() {
                        @Override
                        protected void afterHookedMethod(MethodHookParam param) {
                            if (param.args != null && param.args.length >= 2
                                    && "com.oplus.athena".equals(param.args[1])) {
                                param.setResult(Boolean.TRUE);
                            }
                        }
                    }
            );
            XposedBridge.log("[onclite-oos16] Hooked OplusMBAStartActivityHelper.checkAppAvailable()");
        } catch (Throwable t) {
            if (!(t instanceof XposedHelpers.ClassNotFoundError)) {
                XposedBridge.log("[onclite-oos16] Failed to hook checkAppAvailable(): " + t);
            }
        }

        // 2. Replace KillAppWrapper.clearAllTasksExcept() Athena delegation with ActivityManagerWrapper.removeTask()
        try {
            final Class<?> taskArrCls = cl.loadClass("[Lcom.android.systemui.shared.recents.model.Task;");
            XposedHelpers.findAndHookMethod(
                    "com.oplus.quickstep.memory.KillAppWrapper",
                    cl,
                    "clearAllTasksExcept",
                    Context.class,
                    String.class,
                    taskArrCls,
                    new XC_MethodReplacement() {
                        @Override
                        protected Object replaceHookedMethod(MethodHookParam param) {
                            clearRecentTasksViaAmw(cl, param.args != null && param.args.length >= 3 ? param.args[2] : null);
                            return null;
                        }
                    }
            );
            XposedBridge.log("[onclite-oos16] Hooked KillAppWrapper.clearAllTasksExcept() -> ActivityManagerWrapper");
        } catch (Throwable t) {
            if (!(t instanceof ClassNotFoundException) && !(t instanceof XposedHelpers.ClassNotFoundError)) {
                XposedBridge.log("[onclite-oos16] Failed to hook KillAppWrapper.clearAllTasksExcept(): " + t);
            }
        }
    }

    private static void clearRecentTasksViaAmw(ClassLoader cl, Object exceptTasksObj) {
        try {
            java.util.Set<Integer> exceptIds = new java.util.HashSet<Integer>();
            if (exceptTasksObj instanceof Object[]) {
                for (Object task : (Object[]) exceptTasksObj) {
                    if (task == null) {
                        continue;
                    }
                    try {
                        java.lang.reflect.Field keyField = task.getClass().getField("key");
                        Object key = keyField.get(task);
                        if (key != null) {
                            java.lang.reflect.Field idField = key.getClass().getField("id");
                            exceptIds.add(idField.getInt(key));
                        }
                    } catch (Throwable ignored) {
                    }
                }
            }

            Class<?> amwCls = cl.loadClass("com.android.systemui.shared.system.ActivityManagerWrapper");
            Object amw = amwCls.getMethod("getInstance").invoke(null);
            if (amw == null) {
                return;
            }
            java.lang.reflect.Method getRecent = amwCls.getMethod("getRecentTasks", int.class, int.class);
            java.lang.reflect.Method removeTask = amwCls.getMethod("removeTask", int.class);
            Object listObj = getRecent.invoke(amw, 100, 0);
            int removed = 0;
            if (listObj instanceof java.util.List) {
                for (Object info : (java.util.List<?>) listObj) {
                    if (info == null) {
                        continue;
                    }
                    int taskId = -1;
                    try {
                        taskId = info.getClass().getField("taskId").getInt(info);
                    } catch (Throwable ignored) {
                        try {
                            taskId = info.getClass().getField("id").getInt(info);
                        } catch (Throwable ignored2) {
                        }
                    }
                    if (taskId > 0 && !exceptIds.contains(taskId)) {
                        try {
                            removeTask.invoke(amw, taskId);
                            removed++;
                        } catch (Throwable t) {
                            XposedBridge.log("[onclite-oos16] removeTask(" + taskId + ") error: " + t);
                        }
                    }
                }
            } else if (exceptIds.isEmpty()) {
                amwCls.getMethod("removeAllRecentTasks").invoke(amw);
            }
            XposedBridge.log("[onclite-oos16] Clear All removed " + removed + " tasks (kept " + exceptIds.size() + ")");
        } catch (Throwable t) {
            XposedBridge.log("[onclite-oos16] clearRecentTasksViaAmw error: " + t);
        }
    }
}
