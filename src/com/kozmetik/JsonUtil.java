package com.kozmetik;

import java.util.HashMap;
import java.util.Map;

public class JsonUtil {

    public static String esc(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"':  sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 32) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    public static String str(String s) {
        return "\"" + esc(s) + "\"";
    }

    public static String ok(String dataJson) {
        return "{\"ok\":true,\"data\":" + dataJson + "}";
    }

    public static String error(String message) {
        return "{\"ok\":false,\"error\":" + str(message) + "}";
    }

    
    public static Map<String, String> parseObject(String json) {
        Map<String, String> map = new HashMap<>();
        if (json == null) return map;
        String s = json.trim();
        if (!s.startsWith("{") || !s.endsWith("}")) return map;

        int i = 1;
        int n = s.length() - 1;

        while (i < n) {
            while (i < n && (Character.isWhitespace(s.charAt(i)) || s.charAt(i) == ',')) i++;
            if (i >= n) break;

            if (s.charAt(i) != '"') break;
            int[] nextIdx = new int[1];
            String key = readQuotedString(s, i, nextIdx);
            i = nextIdx[0];

            while (i < n && Character.isWhitespace(s.charAt(i))) i++;
            if (i >= n || s.charAt(i) != ':') break;
            i++;
            while (i < n && Character.isWhitespace(s.charAt(i))) i++;
            if (i >= n) break;

            String val;
            if (s.charAt(i) == '"') {
                val = readQuotedString(s, i, nextIdx);
                i = nextIdx[0];
            } else {
                int start = i;
                while (i < n && s.charAt(i) != ',') i++;
                val = s.substring(start, i).trim();
                if ("null".equals(val)) val = "";
            }
            map.put(key, val);
        }
        return map;
    }

    private static String readQuotedString(String s, int startQuote, int[] outNextIndex) {
        StringBuilder sb = new StringBuilder();
        int i = startQuote + 1;
        while (i < s.length()) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < s.length()) {
                char next = s.charAt(i + 1);
                switch (next) {
                    case '"': sb.append('"'); break;
                    case '\\': sb.append('\\'); break;
                    case 'n': sb.append('\n'); break;
                    case 'r': sb.append('\r'); break;
                    case 't': sb.append('\t'); break;
                    case '/': sb.append('/'); break;
                    default: sb.append(next);
                }
                i += 2;
            } else if (c == '"') {
                outNextIndex[0] = i + 1;
                return sb.toString();
            } else {
                sb.append(c);
                i++;
            }
        }
        outNextIndex[0] = i;
        return sb.toString();
    }
}