package de.robv.android.xposed;
public class XposedHelpers {
    public static class ClassNotFoundError extends Error {}
    public static XC_MethodHook.Unhook findAndHookMethod(String className, ClassLoader classLoader, String methodName, Object... parameterTypesAndCallback) { return null; }
    public static int getIntField(Object obj, String fieldName) { return 0; }
    public static boolean getBooleanField(Object obj, String fieldName) { return false; }
    public static void setBooleanField(Object obj, String fieldName, boolean value) {}
    public static Object callMethod(Object obj, String methodName, Object... args) { return null; }
}
