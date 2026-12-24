.class public Lcom/oplus/settings/privacy/sdk/SoftRpmb;
.super Ljava/lang/Object;
.source "SoftRpmb.java"


# static fields
.field private static final CMD_DELETE:I = 0xfa4

.field private static final CMD_ENROLL:I = 0xfa1

.field private static final CMD_GET_INFO:I = 0xfa5

.field private static final CMD_MODIFY:I = 0xfa3

.field private static final CMD_RESET_ALL:I = 0xfa7

.field private static final CMD_VERIFY:I = 0xfa2

.field private static final FIXED_HANDLER:[B

.field private static final FIXED_TOKEN:[B

.field private static final P_CHALLENGE:I = 0xce

.field private static final P_COMMON0:I = 0xd5

.field private static final P_COMMON1:I = 0xd6

.field private static final P_COMMON2:I = 0xd7

.field private static final P_COMMON3:I = 0xd8

.field private static final P_HANDLER:I = 0xd1

.field private static final P_HIDE_EMAIL:I = 0xd9

.field private static final P_INFO_BUFFER:I = 0xd0

.field private static final P_INFO_TYPE:I = 0xcf

.field private static final P_PWD_INFO:I = 0xca

.field private static final P_PWD_LOCK_TIME:I = 0xd4

.field private static final P_PWD_RETRY:I = 0xd3

.field private static final P_PWD_TYPE:I = 0xd2

.field private static final P_Q_LOCK_TIME:I = 0xdc

.field private static final P_Q_RETRY:I = 0xdb

.field private static final P_SECURE_INFO:I = 0xcb

.field private static final P_TYPE:I = 0xc9

.field private static final P_VERIFY_BUF:I = 0xcd

.field private static final P_VERIFY_TYPE:I = 0xcc

.field private static final P_VERSION:I = 0xc8

.field private static final STORE_PATH:Ljava/lang/String; = "/data/data/com.android.settings/files/soft_rpmb.properties"


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 50
    const/16 v0, 0x8

    new-array v0, v0, [B

    fill-array-data v0, :array_14

    sput-object v0, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    .line 53
    nop

    .line 54
    const-string v0, "OPLUS_SOFT_RPMB_TOKEN_0123456789OPLUS_SOFT_RPMB_TOKEN_0123456789"

    invoke-virtual {v0}, Ljava/lang/String;->getBytes()[B

    move-result-object v0

    sput-object v0, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_TOKEN:[B

    .line 53
    return-void

    nop

    :array_14
    .array-data 1
        0x4ft
        0x50t
        0x4ct
        0x55t
        0x53t
        0x5ft
        0x48t
        0x31t
    .end array-data
.end method

.method public constructor <init>()V
    .registers 1

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static buildResp(IILjava/util/Map;)[B
    .registers 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(II",
            "Ljava/util/Map<",
            "Ljava/lang/Integer;",
            "[B>;)[B"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 213
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 214
    new-instance v1, Ljava/io/DataOutputStream;

    invoke-direct {v1, v0}, Ljava/io/DataOutputStream;-><init>(Ljava/io/OutputStream;)V

    .line 215
    invoke-virtual {v1, p0}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 216
    invoke-virtual {v1, p1}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 217
    invoke-interface {p2}, Ljava/util/Map;->size()I

    move-result p0

    invoke-virtual {v1, p0}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 218
    invoke-interface {p2}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_1f
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result p1

    if-eqz p1, :cond_46

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map$Entry;

    .line 219
    invoke-interface {p1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, [B

    .line 220
    invoke-interface {p1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    invoke-virtual {v1, p1}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 221
    array-length p1, p2

    invoke-virtual {v1, p1}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 222
    invoke-virtual {v1, p2}, Ljava/io/DataOutputStream;->write([B)V

    .line 223
    goto :goto_1f

    .line 224
    :cond_46
    invoke-virtual {v1}, Ljava/io/DataOutputStream;->flush()V

    .line 225
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    return-object p0
.end method

.method private static fromInt(I)[B
    .registers 3

    .line 265
    const/4 v0, 0x4

    invoke-static {v0}, Ljava/nio/ByteBuffer;->allocate(I)Ljava/nio/ByteBuffer;

    move-result-object v0

    sget-object v1, Ljava/nio/ByteOrder;->BIG_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v0, v1}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/nio/ByteBuffer;->putInt(I)Ljava/nio/ByteBuffer;

    move-result-object p0

    invoke-virtual {p0}, Ljava/nio/ByteBuffer;->array()[B

    move-result-object p0

    return-object p0
.end method

.method private static getBytes(Ljava/util/Properties;Ljava/lang/String;)[B
    .registers 2

    .line 255
    invoke-virtual {p0, p1}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 256
    if-nez p0, :cond_8

    const/4 p0, 0x0

    goto :goto_10

    :cond_8
    invoke-static {}, Ljava/util/Base64;->getDecoder()Ljava/util/Base64$Decoder;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/util/Base64$Decoder;->decode(Ljava/lang/String;)[B

    move-result-object p0

    :goto_10
    return-object p0
.end method

.method static synthetic lambda$processCmdV2$0(Ljava/lang/String;Ljava/lang/Object;)Z
    .registers 2

    .line 189
    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private static loadProps()Ljava/util/Properties;
    .registers 3

    .line 229
    new-instance v0, Ljava/util/Properties;

    invoke-direct {v0}, Ljava/util/Properties;-><init>()V

    .line 230
    new-instance v1, Ljava/io/File;

    const-string v2, "/data/data/com.android.settings/files/soft_rpmb.properties"

    invoke-direct {v1, v2}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 231
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v2

    if-eqz v2, :cond_29

    .line 232
    :try_start_12
    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, v1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_17} :catch_28

    .line 233
    :try_start_17
    invoke-virtual {v0, v2}, Ljava/util/Properties;->load(Ljava/io/InputStream;)V
    :try_end_1a
    .catchall {:try_start_17 .. :try_end_1a} :catchall_1e

    .line 234
    :try_start_1a
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V
    :try_end_1d
    .catch Ljava/lang/Exception; {:try_start_1a .. :try_end_1d} :catch_28

    goto :goto_29

    .line 232
    :catchall_1e
    move-exception v1

    :try_start_1f
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V
    :try_end_22
    .catchall {:try_start_1f .. :try_end_22} :catchall_23

    goto :goto_27

    :catchall_23
    move-exception v2

    :try_start_24
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_27
    throw v1
    :try_end_28
    .catch Ljava/lang/Exception; {:try_start_24 .. :try_end_28} :catch_28

    .line 234
    :catch_28
    move-exception v1

    .line 236
    :cond_29
    :goto_29
    return-object v0
.end method

.method public static declared-synchronized processCmdV2([B)[B
    .registers 24

    move-object/from16 v0, p0

    const-class v1, Lcom/oplus/settings/privacy/sdk/SoftRpmb;

    monitor-enter v1

    .line 57
    if-eqz v0, :cond_4d5

    :try_start_7
    array-length v3, v0
    :try_end_8
    .catchall {:try_start_7 .. :try_end_8} :catchall_4d2

    const/16 v4, 0xc

    if-ge v3, v4, :cond_10

    const/16 v19, 0x0

    goto/16 :goto_4d7

    .line 59
    :cond_10
    :try_start_10
    invoke-static {v0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v0

    sget-object v3, Ljava/nio/ByteOrder;->BIG_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v0, v3}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v0

    .line 60
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->getInt()I

    move-result v3

    .line 61
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->getInt()I

    .line 62
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->getInt()I

    move-result v4

    .line 64
    new-instance v5, Ljava/util/LinkedHashMap;

    invoke-direct {v5}, Ljava/util/LinkedHashMap;-><init>()V

    .line 65
    const/4 v6, 0x0

    move v7, v6

    :goto_2c
    const/16 v8, 0x8

    if-ge v7, v4, :cond_56

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v9

    if-lt v9, v8, :cond_56

    .line 66
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->getInt()I

    move-result v9

    .line 67
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->getInt()I

    move-result v10

    .line 68
    if-ltz v10, :cond_56

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v11

    if-le v10, v11, :cond_47

    goto :goto_56

    .line 69
    :cond_47
    new-array v8, v10, [B

    .line 70
    invoke-virtual {v0, v8}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;

    .line 71
    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    invoke-interface {v5, v9, v8}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 65
    add-int/lit8 v7, v7, 0x1

    goto :goto_2c

    .line 74
    :cond_56
    :goto_56
    const/16 v0, 0xc9

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-interface {v5, v4}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v4

    const/4 v7, 0x1

    if-eqz v4, :cond_72

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-interface {v5, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [B

    invoke-static {v0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->toInt([B)I

    move-result v0

    goto :goto_73

    :cond_72
    move v0, v7

    .line 75
    :goto_73
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "t"

    invoke-virtual {v4, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v9, "_"

    invoke-virtual {v4, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    .line 76
    sget-object v9, Ljava/lang/System;->err:Ljava/io/PrintStream;

    invoke-static {v3}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;

    move-result-object v10

    invoke-interface {v5}, Ljava/util/Map;->keySet()Ljava/util/Set;

    move-result-object v11

    invoke-static {v11}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v11

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "SoftRpmb: cmd=0x"

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    const-string v12, " bizType="

    invoke-virtual {v10, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v10, " keys="

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    .line 78
    invoke-static {}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->loadProps()Ljava/util/Properties;

    move-result-object v0

    .line 79
    new-instance v9, Ljava/util/LinkedHashMap;

    invoke-direct {v9}, Ljava/util/LinkedHashMap;-><init>()V

    .line 81
    const/16 v10, 0xfa1

    const/16 v11, 0xd1

    const/16 v12, 0xce

    if-ne v3, v10, :cond_13f

    .line 82
    invoke-interface {v5}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_dd
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v7

    if-eqz v7, :cond_10c

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/util/Map$Entry;

    .line 83
    invoke-interface {v7}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v8

    invoke-static {v8}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v8

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-interface {v7}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, [B

    invoke-static {v0, v8, v7}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    .line 84
    goto :goto_dd

    .line 85
    :cond_10c
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "enrolled"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "1"

    invoke-virtual {v0, v4, v5}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    .line 86
    invoke-static {v0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->saveProps(Ljava/util/Properties;)V

    .line 87
    invoke-static {v12}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v4, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_TOKEN:[B

    invoke-interface {v9, v0, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 88
    invoke-static {v11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v4, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    invoke-interface {v9, v0, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 89
    invoke-static {v3, v6, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_13d
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_13d} :catch_4b1
    .catchall {:try_start_10 .. :try_end_13d} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 92
    :cond_13f
    const/16 v10, 0xfa5

    const/16 v13, 0xdc

    const/16 v14, 0xdb

    const/16 v15, 0xd4

    const/16 v16, 0xd3

    const/16 v17, 0x5

    const/16 v18, 0xd2

    if-ne v3, v10, :cond_1fd

    .line 93
    :try_start_14f
    const-string v5, "1"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v10, "enrolled"

    invoke-virtual {v8, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v0, v8}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v5, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    .line 94
    if-nez v5, :cond_17c

    .line 95
    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v4

    invoke-interface {v9, v0, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const/16 v19, 0x0

    goto :goto_1cb

    .line 97
    :cond_17c
    const/16 v5, 0x9

    new-array v8, v5, [I

    fill-array-data v8, :array_4da

    .line 99
    move v10, v6

    :goto_184
    if-ge v10, v5, :cond_1ab

    aget v12, v8, v10
    :try_end_188
    .catch Ljava/lang/Exception; {:try_start_14f .. :try_end_188} :catch_4b1
    .catchall {:try_start_14f .. :try_end_188} :catchall_4d2

    .line 100
    const/16 v19, 0x0

    :try_start_18a
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->getBytes(Ljava/util/Properties;Ljava/lang/String;)[B

    move-result-object v2

    .line 101
    if-eqz v2, :cond_1a8

    invoke-static {v12}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v12

    invoke-interface {v9, v12, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 99
    :cond_1a8
    add-int/lit8 v10, v10, 0x1

    goto :goto_184

    .line 103
    :cond_1ab
    const/16 v19, 0x0

    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-interface {v9, v0}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1c2

    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {v7}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v2

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 104
    :cond_1c2
    invoke-static {v11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v2, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 106
    :goto_1cb
    invoke-static/range {v16 .. v16}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static/range {v17 .. v17}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v2

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 107
    invoke-static {v15}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v2

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 108
    invoke-static {v14}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static/range {v17 .. v17}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v2

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 109
    invoke-static {v13}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    invoke-static {v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v2

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 110
    invoke-static {v3, v6, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_1fb
    .catch Ljava/lang/Exception; {:try_start_18a .. :try_end_1fb} :catch_356
    .catchall {:try_start_18a .. :try_end_1fb} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 113
    :cond_1fd
    const/16 v19, 0x0

    const/16 v2, 0xfa2

    const/4 v10, 0x2

    move/from16 p0, v11

    const/4 v11, 0x4

    const/16 v20, -0x1

    if-ne v3, v2, :cond_359

    .line 114
    const/16 v18, 0xcc

    :try_start_20b
    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-interface {v5, v2}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_224

    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-interface {v5, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [B

    invoke-static {v2}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->toInt([B)I

    move-result v2

    goto :goto_226

    :cond_224
    move/from16 v2, v20

    .line 115
    :goto_226
    const/16 v18, 0xcd

    move/from16 v21, v13

    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v13

    invoke-interface {v5, v13}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, [B

    .line 116
    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v13, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    move/from16 v22, v14

    const-string v14, "202"

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-virtual {v13}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v13

    invoke-static {v0, v13}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->getBytes(Ljava/util/Properties;Ljava/lang/String;)[B

    move-result-object v13

    .line 117
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v14, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v14, "203"

    invoke-virtual {v4, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v0, v4}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->getBytes(Ljava/util/Properties;Ljava/lang/String;)[B

    move-result-object v0

    .line 119
    nop

    .line 120
    if-eqz v5, :cond_2d7

    .line 121
    if-ne v2, v7, :cond_285

    if-eqz v13, :cond_285

    .line 122
    sget-object v0, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    invoke-static {v13, v0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->sha256Concat([B[B)[B

    move-result-object v0

    .line 123
    if-eqz v0, :cond_27b

    invoke-static {v5, v0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v0

    if-eqz v0, :cond_27b

    .line 124
    move v0, v7

    goto :goto_284

    .line 125
    :cond_27b
    invoke-static {v5, v13}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v0

    if-eqz v0, :cond_283

    .line 126
    move v0, v7

    goto :goto_284

    .line 125
    :cond_283
    move v0, v6

    .line 128
    :goto_284
    goto :goto_2d8

    :cond_285
    if-ne v2, v10, :cond_2b9

    if-eqz v0, :cond_2b9

    .line 130
    invoke-static {v5, v0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v4

    if-eqz v4, :cond_291

    .line 131
    move v0, v7

    goto :goto_2d8

    .line 132
    :cond_291
    array-length v4, v0

    array-length v10, v5

    add-int/2addr v10, v8

    if-lt v4, v10, :cond_2d7

    .line 133
    invoke-static {v0, v11, v11}, Ljava/nio/ByteBuffer;->wrap([BII)Ljava/nio/ByteBuffer;

    move-result-object v4

    sget-object v10, Ljava/nio/ByteOrder;->BIG_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v4, v10}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v4

    invoke-virtual {v4}, Ljava/nio/ByteBuffer;->getInt()I

    move-result v4

    .line 134
    array-length v10, v5

    if-ne v4, v10, :cond_2b7

    array-length v10, v0

    add-int/2addr v4, v8

    if-lt v10, v4, :cond_2b7

    .line 135
    invoke-static {v0, v8, v4}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v0

    .line 136
    invoke-static {v5, v0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v0

    if-eqz v0, :cond_2b7

    move v0, v7

    goto :goto_2b8

    .line 138
    :cond_2b7
    move v0, v6

    :goto_2b8
    goto :goto_2d8

    .line 140
    :cond_2b9
    if-eqz v13, :cond_2c3

    invoke-static {v5, v13}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v4

    if-eqz v4, :cond_2c3

    move v0, v7

    goto :goto_2d8

    .line 141
    :cond_2c3
    if-eqz v0, :cond_2cd

    invoke-static {v5, v0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v0

    if-eqz v0, :cond_2cd

    move v0, v7

    goto :goto_2d8

    .line 142
    :cond_2cd
    sget-object v0, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_TOKEN:[B

    invoke-static {v5, v0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v0

    if-eqz v0, :cond_2d7

    move v0, v7

    goto :goto_2d8

    .line 145
    :cond_2d7
    move v0, v6

    :goto_2d8
    sget-object v4, Ljava/lang/System;->err:Ljava/io/PrintStream;

    .line 146
    if-nez v5, :cond_2df

    move/from16 v5, v20

    goto :goto_2e0

    :cond_2df
    array-length v5, v5

    :goto_2e0
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "SoftRpmb: VERIFY vType="

    invoke-virtual {v8, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v8, " inLen="

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " ok="

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 145
    invoke-virtual {v4, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    .line 149
    invoke-static/range {v16 .. v16}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static/range {v17 .. v17}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v4

    invoke-interface {v9, v2, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 150
    invoke-static {v15}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static {v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v4

    invoke-interface {v9, v2, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 151
    invoke-static/range {v22 .. v22}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static/range {v17 .. v17}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v4

    invoke-interface {v9, v2, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 152
    invoke-static/range {v21 .. v21}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static {v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->fromInt(I)[B

    move-result-object v4

    invoke-interface {v9, v2, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 153
    if-eqz v0, :cond_350

    .line 154
    invoke-static {v12}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v2, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_TOKEN:[B

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 155
    invoke-static/range {p0 .. p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v2, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 156
    invoke-static {v3, v6, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_34e
    .catch Ljava/lang/Exception; {:try_start_20b .. :try_end_34e} :catch_356
    .catchall {:try_start_20b .. :try_end_34e} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 158
    :cond_350
    :try_start_350
    invoke-static {v3, v7, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_354
    .catch Ljava/lang/Exception; {:try_start_350 .. :try_end_354} :catch_356
    .catchall {:try_start_350 .. :try_end_354} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 195
    :catch_356
    move-exception v0

    goto/16 :goto_4b4

    .line 161
    :cond_359
    const/16 v2, 0xfa3

    if-ne v3, v2, :cond_48b

    .line 162
    const/16 v2, 0xcf

    :try_start_35f
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    invoke-interface {v5, v8}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_378

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    invoke-interface {v5, v8}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, [B

    invoke-static {v8}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->toInt([B)I

    move-result v8

    goto :goto_379

    :cond_378
    move v8, v6

    .line 163
    :goto_379
    const/16 v13, 0xd0

    invoke-static {v13}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v14

    invoke-interface {v5, v14}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v14

    check-cast v14, [B

    .line 164
    sget-object v15, Ljava/lang/System;->err:Ljava/io/PrintStream;

    .line 165
    if-nez v14, :cond_38c

    move/from16 v6, v20

    goto :goto_38d

    :cond_38c
    array-length v6, v14

    :goto_38d
    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "SoftRpmb: MODIFY infoType="

    invoke-virtual {v13, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v13, " bufLen="

    invoke-virtual {v2, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 164
    invoke-virtual {v15, v2}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    .line 166
    if-ne v8, v7, :cond_3f2

    if-eqz v14, :cond_3f2

    .line 167
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v6, "202"

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v14}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    .line 168
    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-interface {v5, v2}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_427

    .line 169
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v6, "210"

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static/range {v18 .. v18}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-interface {v5, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, [B

    invoke-static {v0, v2, v6}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    goto :goto_427

    .line 171
    :cond_3f2
    if-ne v8, v10, :cond_40d

    if-eqz v14, :cond_40d

    .line 172
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v6, "203"

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v14}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    goto :goto_427

    .line 173
    :cond_40d
    if-ne v8, v11, :cond_427

    if-eqz v14, :cond_427

    .line 174
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v6, "217"

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v14}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    .line 176
    :cond_427
    :goto_427
    invoke-interface {v5}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_42f
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_46f

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/util/Map$Entry;

    .line 177
    invoke-interface {v5}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    .line 178
    if-eq v6, v12, :cond_46a

    const/16 v7, 0xcf

    if-eq v6, v7, :cond_46c

    const/16 v8, 0xd0

    if-eq v6, v8, :cond_46e

    .line 179
    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v5}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, [B

    invoke-static {v0, v6, v5}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V

    goto :goto_46e

    .line 178
    :cond_46a
    const/16 v7, 0xcf

    :cond_46c
    const/16 v8, 0xd0

    .line 181
    :cond_46e
    :goto_46e
    goto :goto_42f

    .line 182
    :cond_46f
    invoke-static {v0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->saveProps(Ljava/util/Properties;)V

    .line 183
    invoke-static {v12}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v2, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_TOKEN:[B

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 184
    invoke-static/range {p0 .. p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    sget-object v2, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->FIXED_HANDLER:[B

    invoke-interface {v9, v0, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 185
    const/4 v0, 0x0

    invoke-static {v3, v0, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_489
    .catch Ljava/lang/Exception; {:try_start_35f .. :try_end_489} :catch_356
    .catchall {:try_start_35f .. :try_end_489} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 188
    :cond_48b
    const/16 v2, 0xfa4

    if-eq v3, v2, :cond_49b

    const/16 v2, 0xfa7

    if-ne v3, v2, :cond_494

    goto :goto_49b

    .line 194
    :cond_494
    const/4 v0, 0x0

    :try_start_495
    invoke-static {v3, v0, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_499
    .catch Ljava/lang/Exception; {:try_start_495 .. :try_end_499} :catch_356
    .catchall {:try_start_495 .. :try_end_499} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 189
    :cond_49b
    :goto_49b
    :try_start_49b
    invoke-virtual {v0}, Ljava/util/Properties;->keySet()Ljava/util/Set;

    move-result-object v2

    new-instance v5, Lcom/oplus/settings/privacy/sdk/SoftRpmb$0;

    invoke-direct {v5, v4}, Lcom/oplus/settings/privacy/sdk/SoftRpmb$0;-><init>(Ljava/lang/String;)V

    invoke-interface {v2, v5}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 190
    invoke-static {v0}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->saveProps(Ljava/util/Properties;)V

    .line 191
    const/4 v0, 0x0

    invoke-static {v3, v0, v9}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->buildResp(IILjava/util/Map;)[B

    move-result-object v0
    :try_end_4af
    .catch Ljava/lang/Exception; {:try_start_49b .. :try_end_4af} :catch_356
    .catchall {:try_start_49b .. :try_end_4af} :catchall_4d2

    monitor-exit v1

    return-object v0

    .line 195
    :catch_4b1
    move-exception v0

    const/16 v19, 0x0

    .line 196
    :goto_4b4
    :try_start_4b4
    sget-object v2, Ljava/lang/System;->err:Ljava/io/PrintStream;

    invoke-static {v0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "SoftRpmb: exception="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    :try_end_4d0
    .catchall {:try_start_4b4 .. :try_end_4d0} :catchall_4d2

    .line 197
    monitor-exit v1

    return-object v19

    .line 56
    :catchall_4d2
    move-exception v0

    :try_start_4d3
    monitor-exit v1
    :try_end_4d4
    .catchall {:try_start_4d3 .. :try_end_4d4} :catchall_4d2

    throw v0

    .line 57
    :cond_4d5
    const/16 v19, 0x0

    :goto_4d7
    monitor-exit v1

    return-object v19

    nop

    :array_4da
    .array-data 4
        0xc8
        0xd2
        0xcb
        0xd0
        0xd5
        0xd6
        0xd7
        0xd8
        0xd9
    .end array-data
.end method

.method private static putBytes(Ljava/util/Properties;Ljava/lang/String;[B)V
    .registers 4

    .line 251
    if-eqz p2, :cond_d

    invoke-static {}, Ljava/util/Base64;->getEncoder()Ljava/util/Base64$Encoder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/util/Base64$Encoder;->encodeToString([B)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, p1, p2}, Ljava/util/Properties;->setProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    .line 252
    :cond_d
    return-void
.end method

.method private static saveProps(Ljava/util/Properties;)V
    .registers 4

    .line 241
    :try_start_0
    new-instance v0, Ljava/io/File;

    const-string v1, "/data/data/com.android.settings/files/soft_rpmb.properties"

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 242
    invoke-virtual {v0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v1

    .line 243
    if-eqz v1, :cond_16

    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v2

    if-nez v2, :cond_16

    invoke-virtual {v1}, Ljava/io/File;->mkdirs()Z

    .line 244
    :cond_16
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1b
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_1b} :catch_2e

    .line 245
    :try_start_1b
    const-string v0, "SoftRpmb"

    invoke-virtual {p0, v1, v0}, Ljava/util/Properties;->store(Ljava/io/OutputStream;Ljava/lang/String;)V
    :try_end_20
    .catchall {:try_start_1b .. :try_end_20} :catchall_24

    .line 246
    :try_start_20
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_23
    .catch Ljava/lang/Exception; {:try_start_20 .. :try_end_23} :catch_2e

    goto :goto_2f

    .line 244
    :catchall_24
    move-exception p0

    :try_start_25
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_28
    .catchall {:try_start_25 .. :try_end_28} :catchall_29

    goto :goto_2d

    :catchall_29
    move-exception v0

    :try_start_2a
    invoke-virtual {p0, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2d
    throw p0
    :try_end_2e
    .catch Ljava/lang/Exception; {:try_start_2a .. :try_end_2e} :catch_2e

    .line 247
    :catch_2e
    move-exception p0

    :goto_2f
    nop

    .line 248
    return-void
.end method

.method private static sha256Concat([B[B)[B
    .registers 3

    .line 203
    :try_start_0
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 204
    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->update([B)V

    .line 205
    invoke-virtual {v0, p1}, Ljava/security/MessageDigest;->update([B)V

    .line 206
    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object p0
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_10} :catch_11

    return-object p0

    .line 207
    :catch_11
    move-exception p0

    .line 208
    const/4 p0, 0x0

    return-object p0
.end method

.method private static toInt([B)I
    .registers 3

    .line 260
    if-eqz p0, :cond_16

    array-length v0, p0

    const/4 v1, 0x4

    if-ge v0, v1, :cond_7

    goto :goto_16

    .line 261
    :cond_7
    invoke-static {p0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object p0

    sget-object v0, Ljava/nio/ByteOrder;->BIG_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {p0, v0}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object p0

    invoke-virtual {p0}, Ljava/nio/ByteBuffer;->getInt()I

    move-result p0

    return p0

    .line 260
    :cond_16
    :goto_16
    const/4 p0, 0x0

    return p0
.end method
