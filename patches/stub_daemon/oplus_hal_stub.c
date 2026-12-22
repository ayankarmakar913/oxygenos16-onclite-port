#include <dlfcn.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

typedef struct AIBinder AIBinder;
typedef struct AIBinder_Class AIBinder_Class;
typedef struct AParcel AParcel;
typedef int32_t binder_status_t;
typedef uint32_t transaction_code_t;

#define STATUS_OK 0
#define STATUS_UNKNOWN_TRANSACTION (-74)

typedef void* (*onCreate_t)(void* args);
typedef void (*onDestroy_t)(void* userData);
typedef binder_status_t (*onTransact_t)(AIBinder* binder, transaction_code_t code, const AParcel* in, AParcel* out);

typedef AIBinder_Class* (*fn_Class_define)(const char*, onCreate_t, onDestroy_t, onTransact_t);
typedef AIBinder* (*fn_new)(const AIBinder_Class*, void*);
typedef void (*fn_incStrong)(AIBinder*);
typedef binder_status_t (*fn_addService)(AIBinder*, const char*);
typedef void (*fn_startThreadPool)(void);
typedef void (*fn_joinThreadPool)(void);
typedef void (*fn_setThreadPoolMax)(uint32_t);
typedef binder_status_t (*fn_AParcel_writeInt32)(AParcel*, int32_t);

static fn_AParcel_writeInt32 g_writeInt32 = NULL;

static void* on_create(void* args) { return args ? args : (void*)1; }
static void on_destroy(void* userData) { (void)userData; }
static binder_status_t on_transact(AIBinder* binder, transaction_code_t code, const AParcel* in, AParcel* out) {
    (void)binder; (void)code; (void)in; (void)out;
    return STATUS_UNKNOWN_TRANSACTION;
}

static binder_status_t on_transact_ok(AIBinder* binder, transaction_code_t code, const AParcel* in, AParcel* out) {
    (void)binder; (void)code; (void)in;
    if (out && g_writeInt32) {
        g_writeInt32(out, 0); /* EX_NONE for Java AIDL readException() */
        g_writeInt32(out, 0); /* Default int/null/0-len reply (registerEventSubscriber, etc.) */
    }
    return STATUS_OK;
}

struct StubEntry {
    const char* name;
    const char* desc;
    onTransact_t handler;
};

static const struct StubEntry kStubs[] = {
    { "vendor.oplus.hardware.stability.oplus_project.IOplusProject/default",
      "vendor.oplus.hardware.stability.oplus_project.IOplusProject",
      on_transact },
    { "vendor.oplus.hardware.performance.IPerformance/default",
      "vendor.oplus.hardware.performance.IPerformance",
      on_transact },
    { "ocenter",
      "com.oplus.ocenter.api.IOCenter",
      on_transact_ok },
};

int main(void) {
    signal(SIGPIPE, SIG_IGN);
    void* lib = dlopen("libbinder_ndk.so", RTLD_NOW);
    if (!lib) {
        fprintf(stderr, "dlopen libbinder_ndk.so failed: %s\n", dlerror());
        return 1;
    }

    fn_Class_define pClassDefine = (fn_Class_define)dlsym(lib, "AIBinder_Class_define");
    fn_new pNew = (fn_new)dlsym(lib, "AIBinder_new");
    fn_incStrong pIncStrong = (fn_incStrong)dlsym(lib, "AIBinder_incStrong");
    fn_addService pAddService = (fn_addService)dlsym(lib, "AServiceManager_addService");
    fn_startThreadPool pStart = (fn_startThreadPool)dlsym(lib, "ABinderProcess_startThreadPool");
    fn_joinThreadPool pJoin = (fn_joinThreadPool)dlsym(lib, "ABinderProcess_joinThreadPool");
    fn_setThreadPoolMax pSetMax = (fn_setThreadPoolMax)dlsym(lib, "ABinderProcess_setThreadPoolMaxThreadCount");
    g_writeInt32 = (fn_AParcel_writeInt32)dlsym(lib, "AParcel_writeInt32");

    if (!pClassDefine || !pNew || !pIncStrong || !pAddService || !pStart || !pJoin) {
        fprintf(stderr, "missing libbinder_ndk symbol(s)\n");
        return 2;
    }

    if (pSetMax) pSetMax(2);

    int ok = 0;
    size_t n = sizeof(kStubs) / sizeof(kStubs[0]);
    for (size_t i = 0; i < n; i++) {
        AIBinder_Class* cls = pClassDefine(kStubs[i].desc, on_create, on_destroy, kStubs[i].handler);
        if (!cls) {
            fprintf(stderr, "Class_define failed for %s\n", kStubs[i].name);
            continue;
        }
        AIBinder* b = pNew(cls, (void*)1);
        if (!b) {
            fprintf(stderr, "AIBinder_new failed for %s\n", kStubs[i].name);
            continue;
        }
        binder_status_t st = pAddService(b, kStubs[i].name);
        fprintf(stderr, "addService(%s) -> %d\n", kStubs[i].name, st);
        if (st == STATUS_OK) ok++;
        pIncStrong(b);
    }
    if (ok == 0) return 3;
    pStart();
    pJoin();
    return 0;
}
