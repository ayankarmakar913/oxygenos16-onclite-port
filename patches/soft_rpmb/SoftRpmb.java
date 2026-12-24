package com.oplus.settings.privacy.sdk;

import java.io.ByteArrayOutputStream;
import java.io.DataOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Properties;

public class SoftRpmb {
    private static final String STORE_PATH = "/data/data/com.android.settings/files/soft_rpmb.properties";

    private static final int CMD_ENROLL = 0xfa1;
    private static final int CMD_VERIFY = 0xfa2;
    private static final int CMD_MODIFY = 0xfa3;
    private static final int CMD_DELETE = 0xfa4;
    private static final int CMD_GET_INFO = 0xfa5;
    private static final int CMD_RESET_ALL = 0xfa7;

    private static final int P_VERSION = 0xc8;      // 200
    private static final int P_TYPE = 0xc9;         // 201
    private static final int P_PWD_INFO = 0xca;     // 202
    private static final int P_SECURE_INFO = 0xcb;  // 203
    private static final int P_VERIFY_TYPE = 0xcc;  // 204
    private static final int P_VERIFY_BUF = 0xcd;   // 205
    private static final int P_CHALLENGE = 0xce;    // 206
    private static final int P_INFO_TYPE = 0xcf;    // 207
    private static final int P_INFO_BUFFER = 0xd0;  // 208
    private static final int P_HANDLER = 0xd1;      // 209
    private static final int P_PWD_TYPE = 0xd2;     // 210
    private static final int P_PWD_RETRY = 0xd3;    // 211
    private static final int P_PWD_LOCK_TIME = 0xd4;// 212
    private static final int P_COMMON0 = 0xd5;      // 213
    private static final int P_COMMON1 = 0xd6;      // 214
    private static final int P_COMMON2 = 0xd7;      // 215
    private static final int P_COMMON3 = 0xd8;      // 216
    private static final int P_HIDE_EMAIL = 0xd9;   // 217
    private static final int P_Q_RETRY = 0xdb;      // 219
    private static final int P_Q_LOCK_TIME = 0xdc;  // 220

    // MUST be 8 bytes! PrivacyPasswordController.checkPassword() allocates new byte[0x28]
    // (32-byte SHA-256 of password + 8-byte mHandler) and throws ArrayIndexOutOfBoundsException otherwise.
    private static final byte[] FIXED_HANDLER = new byte[] { 0x4f, 0x50, 0x4c, 0x55, 0x53, 0x5f, 0x48, 0x31 };
    // MUST be 64 bytes (0x40)! modifyPasswordByChallenge() and modifyAnswerByChallenge()
    // both enforce challenge.length == 0x40 and throw IllegalArgumentException otherwise.
    private static final byte[] FIXED_TOKEN =
            "OPLUS_SOFT_RPMB_TOKEN_0123456789OPLUS_SOFT_RPMB_TOKEN_0123456789".getBytes();

    public static synchronized byte[] processCmdV2(byte[] req) {
        if (req == null || req.length < 12) return null;
        try {
            ByteBuffer bb = ByteBuffer.wrap(req).order(ByteOrder.BIG_ENDIAN);
            int cmd = bb.getInt();
            bb.getInt(); // 0x2710
            int paramNum = bb.getInt();

            Map<Integer, byte[]> params = new LinkedHashMap<>();
            for (int i = 0; i < paramNum && bb.remaining() >= 8; i++) {
                int pType = bb.getInt();
                int pLen = bb.getInt();
                if (pLen < 0 || pLen > bb.remaining()) break;
                byte[] val = new byte[pLen];
                bb.get(val);
                params.put(pType, val);
            }

            int bizType = params.containsKey(P_TYPE) ? toInt(params.get(P_TYPE)) : 1;
            String prefix = "t" + bizType + "_";
            System.err.println("SoftRpmb: cmd=0x" + Integer.toHexString(cmd) + " bizType=" + bizType + " keys=" + params.keySet());

            Properties props = loadProps();
            Map<Integer, byte[]> resp = new LinkedHashMap<>();

            if (cmd == CMD_ENROLL) {
                for (Map.Entry<Integer, byte[]> e : params.entrySet()) {
                    putBytes(props, prefix + e.getKey(), e.getValue());
                }
                props.setProperty(prefix + "enrolled", "1");
                saveProps(props);
                resp.put(P_CHALLENGE, FIXED_TOKEN);
                resp.put(P_HANDLER, FIXED_HANDLER);
                return buildResp(cmd, 0, resp);
            }

            if (cmd == CMD_GET_INFO) {
                boolean enrolled = "1".equals(props.getProperty(prefix + "enrolled"));
                if (!enrolled) {
                    resp.put(P_PWD_TYPE, fromInt(0));
                } else {
                    int[] keys = { P_VERSION, P_PWD_TYPE, P_SECURE_INFO, P_INFO_BUFFER,
                                   P_COMMON0, P_COMMON1, P_COMMON2, P_COMMON3, P_HIDE_EMAIL };
                    for (int k : keys) {
                        byte[] v = getBytes(props, prefix + k);
                        if (v != null) resp.put(k, v);
                    }
                    if (!resp.containsKey(P_PWD_TYPE)) resp.put(P_PWD_TYPE, fromInt(1));
                    resp.put(P_HANDLER, FIXED_HANDLER);
                }
                resp.put(P_PWD_RETRY, fromInt(5));
                resp.put(P_PWD_LOCK_TIME, fromInt(0));
                resp.put(P_Q_RETRY, fromInt(5));
                resp.put(P_Q_LOCK_TIME, fromInt(0));
                return buildResp(cmd, 0, resp);
            }

            if (cmd == CMD_VERIFY) {
                int vType = params.containsKey(P_VERIFY_TYPE) ? toInt(params.get(P_VERIFY_TYPE)) : -1;
                byte[] input = params.get(P_VERIFY_BUF);
                byte[] savedPwd = getBytes(props, prefix + P_PWD_INFO);
                byte[] savedSec = getBytes(props, prefix + P_SECURE_INFO);

                boolean ok = false;
                if (input != null) {
                    if (vType == 1 && savedPwd != null) {
                        byte[] expected = sha256Concat(savedPwd, FIXED_HANDLER);
                        if (expected != null && Arrays.equals(input, expected)) {
                            ok = true;
                        } else if (Arrays.equals(input, savedPwd)) {
                            ok = true;
                        }
                    } else if (vType == 2 && savedSec != null) {
                        // savedSec format: [4B questionId][4B hashLen][32B sha256(answer)]
                        if (Arrays.equals(input, savedSec)) {
                            ok = true;
                        } else if (savedSec.length >= 8 + input.length) {
                            int qHashLen = ByteBuffer.wrap(savedSec, 4, 4).order(ByteOrder.BIG_ENDIAN).getInt();
                            if (qHashLen == input.length && savedSec.length >= 8 + qHashLen) {
                                byte[] savedHash = Arrays.copyOfRange(savedSec, 8, 8 + qHashLen);
                                if (Arrays.equals(input, savedHash)) ok = true;
                            }
                        }
                    } else {
                        if (savedPwd != null && Arrays.equals(input, savedPwd)) ok = true;
                        else if (savedSec != null && Arrays.equals(input, savedSec)) ok = true;
                        else if (Arrays.equals(input, FIXED_TOKEN)) ok = true;
                    }
                }
                System.err.println("SoftRpmb: VERIFY vType=" + vType
                        + " inLen=" + (input == null ? -1 : input.length)
                        + " ok=" + ok);

                resp.put(P_PWD_RETRY, fromInt(5));
                resp.put(P_PWD_LOCK_TIME, fromInt(0));
                resp.put(P_Q_RETRY, fromInt(5));
                resp.put(P_Q_LOCK_TIME, fromInt(0));
                if (ok) {
                    resp.put(P_CHALLENGE, FIXED_TOKEN);
                    resp.put(P_HANDLER, FIXED_HANDLER);
                    return buildResp(cmd, 0, resp);
                }
                return buildResp(cmd, 1, resp);
            }

            if (cmd == CMD_MODIFY) {
                int infoType = params.containsKey(P_INFO_TYPE) ? toInt(params.get(P_INFO_TYPE)) : 0;
                byte[] infoBuf = params.get(P_INFO_BUFFER);
                System.err.println("SoftRpmb: MODIFY infoType=" + infoType
                        + " bufLen=" + (infoBuf == null ? -1 : infoBuf.length));
                if (infoType == 1 && infoBuf != null) {
                    putBytes(props, prefix + P_PWD_INFO, infoBuf);
                    if (params.containsKey(P_PWD_TYPE)) {
                        putBytes(props, prefix + P_PWD_TYPE, params.get(P_PWD_TYPE));
                    }
                } else if (infoType == 2 && infoBuf != null) {
                    putBytes(props, prefix + P_SECURE_INFO, infoBuf);
                } else if (infoType == 4 && infoBuf != null) {
                    putBytes(props, prefix + P_HIDE_EMAIL, infoBuf);
                }
                for (Map.Entry<Integer, byte[]> e : params.entrySet()) {
                    int k = e.getKey();
                    if (k != P_CHALLENGE && k != P_INFO_TYPE && k != P_INFO_BUFFER) {
                        putBytes(props, prefix + k, e.getValue());
                    }
                }
                saveProps(props);
                resp.put(P_CHALLENGE, FIXED_TOKEN);
                resp.put(P_HANDLER, FIXED_HANDLER);
                return buildResp(cmd, 0, resp);
            }

            if (cmd == CMD_DELETE || cmd == CMD_RESET_ALL) {
                props.keySet().removeIf(k -> k.toString().startsWith(prefix));
                saveProps(props);
                return buildResp(cmd, 0, resp);
            }

            return buildResp(cmd, 0, resp);
        } catch (Exception e) {
            System.err.println("SoftRpmb: exception=" + e);
            return null;
        }
    }

    private static byte[] sha256Concat(byte[] a, byte[] b) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(a);
            md.update(b);
            return md.digest();
        } catch (Exception e) {
            return null;
        }
    }

    private static byte[] buildResp(int cmd, int result, Map<Integer, byte[]> params) throws Exception {
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        DataOutputStream dos = new DataOutputStream(baos);
        dos.writeInt(cmd);
        dos.writeInt(result);
        dos.writeInt(params.size());
        for (Map.Entry<Integer, byte[]> e : params.entrySet()) {
            byte[] val = e.getValue();
            dos.writeInt(e.getKey());
            dos.writeInt(val.length);
            dos.write(val);
        }
        dos.flush();
        return baos.toByteArray();
    }

    private static Properties loadProps() {
        Properties p = new Properties();
        File f = new File(STORE_PATH);
        if (f.exists()) {
            try (FileInputStream fis = new FileInputStream(f)) {
                p.load(fis);
            } catch (Exception ignored) {}
        }
        return p;
    }

    private static void saveProps(Properties p) {
        try {
            File f = new File(STORE_PATH);
            File parent = f.getParentFile();
            if (parent != null && !parent.exists()) parent.mkdirs();
            try (FileOutputStream fos = new FileOutputStream(f)) {
                p.store(fos, "SoftRpmb");
            }
        } catch (Exception ignored) {}
    }

    private static void putBytes(Properties p, String key, byte[] val) {
        if (val != null) p.setProperty(key, Base64.getEncoder().encodeToString(val));
    }

    private static byte[] getBytes(Properties p, String key) {
        String s = p.getProperty(key);
        return s == null ? null : Base64.getDecoder().decode(s);
    }

    private static int toInt(byte[] b) {
        if (b == null || b.length < 4) return 0;
        return ByteBuffer.wrap(b).order(ByteOrder.BIG_ENDIAN).getInt();
    }

    private static byte[] fromInt(int v) {
        return ByteBuffer.allocate(4).order(ByteOrder.BIG_ENDIAN).putInt(v).array();
    }
}
