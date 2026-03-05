package util;

import jakarta.servlet.http.HttpServletRequest;
import java.io.InputStream;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.*;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

public class VNPayUtil {
    
    // Cấu hình VNPay - Load từ file properties
    private static String vnp_Version;
    private static String vnp_Command;
    private static String vnp_TmnCode;
    private static String vnp_HashSecret;
    private static String vnp_Url;
    private static String vnp_ReturnUrl;
    
    // Load config từ file properties
    static {
        loadConfig();
    }
    
    private static void loadConfig() {
        Properties props = new Properties();
        try (InputStream input = VNPayUtil.class.getClassLoader()
                .getResourceAsStream("config/vnpay.properties")) {
            
            if (input == null) {
                System.err.println("⚠️ Không tìm thấy file vnpay.properties!");
                System.err.println("⚠️ Sử dụng giá trị mặc định (cần cấu hình lại!)");
                // Fallback values (cần thay đổi)
                vnp_Version = "2.1.0";
                vnp_Command = "pay";
                vnp_TmnCode = "your_tmn_code_here";
                vnp_HashSecret = "your_hash_secret_here";
                vnp_Url = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html";
                vnp_ReturnUrl = "http://localhost:8080/HAH-Restaurant/vnpay-return";
                return;
            }
            
            props.load(input);
            vnp_Version = props.getProperty("vnpay.version", "2.1.0");
            vnp_Command = props.getProperty("vnpay.command", "pay");
            vnp_TmnCode = props.getProperty("vnpay.tmncode");
            vnp_HashSecret = props.getProperty("vnpay.hashsecret");
            vnp_Url = props.getProperty("vnpay.url", "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html");
            
            // Cho phép để trống returnurl để tự động tạo từ request
            String returnUrlProp = props.getProperty("vnpay.returnurl");
            if (returnUrlProp != null && !returnUrlProp.trim().isEmpty()) {
                vnp_ReturnUrl = returnUrlProp.trim();
            } else {
                vnp_ReturnUrl = null; // Sẽ tự động tạo từ request
            }
            
            if (vnp_TmnCode == null || vnp_HashSecret == null) {
                System.err.println("⚠️ Thiếu thông tin cấu hình VNPay trong vnpay.properties!");
            }
            
        } catch (Exception e) {
            System.err.println("❌ Lỗi khi đọc file config VNPay: " + e.getMessage());
            e.printStackTrace();
            // Fallback values
            vnp_Version = "2.1.0";
            vnp_Command = "pay";
            vnp_TmnCode = "your_tmn_code_here";
            vnp_HashSecret = "your_hash_secret_here";
            vnp_Url = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html";
            vnp_ReturnUrl = "http://localhost:8080/HAH-Restaurant/vnpay-return";
        }
    }
    
    public static String createPaymentUrl(HttpServletRequest request, long amount, String orderInfo, String orderId) {
        try {
            // Kiểm tra cấu hình trước khi tạo URL
            if (vnp_TmnCode == null || vnp_TmnCode.equals("your_tmn_code_here") || vnp_TmnCode.trim().isEmpty()) {
                System.err.println("❌ LỖI: TMN Code chưa được cấu hình!");
                System.err.println("❌ Vui lòng cập nhật vnpay.tmncode trong file vnpay.properties");
                System.err.println("❌ Lấy TMN Code từ VNPay merchant portal (sandbox hoặc production)");
                return null;
            }
            
            if (vnp_HashSecret == null || vnp_HashSecret.equals("your_hash_secret_here") || vnp_HashSecret.trim().isEmpty()) {
                System.err.println("❌ LỖI: Hash Secret chưa được cấu hình!");
                System.err.println("❌ Vui lòng cập nhật vnpay.hashsecret trong file vnpay.properties");
                System.err.println("❌ Lấy Hash Secret từ VNPay merchant portal");
                return null;
            }
            
            // Tạo return URL động từ request để tránh lỗi code 72
            String returnUrl = buildReturnUrl(request);
            
            System.out.println("=== VNPay Payment URL Creation ===");
            System.out.println("📝 Order ID: " + orderId);
            System.out.println("💰 Amount: " + amount + " VND");
            System.out.println("📋 Order Info: " + orderInfo);
            System.out.println("🏪 TMN Code: " + vnp_TmnCode);
            System.out.println("🔗 Return URL: " + returnUrl);
            System.out.println("⚙️ Command: " + vnp_Command + " (giá trị cố định, không cần lấy từ VNPay)");
            
            Map<String, String> vnp_Params = new HashMap<>();
            vnp_Params.put("vnp_Version", vnp_Version);
            vnp_Params.put("vnp_Command", vnp_Command);
            vnp_Params.put("vnp_TmnCode", vnp_TmnCode);
            vnp_Params.put("vnp_Amount", String.valueOf(amount * 100)); // VNPay yêu cầu số tiền nhân 100
            vnp_Params.put("vnp_CurrCode", "VND");
            vnp_Params.put("vnp_TxnRef", orderId);
            vnp_Params.put("vnp_OrderInfo", orderInfo);
            vnp_Params.put("vnp_OrderType", "other");
            vnp_Params.put("vnp_Locale", "vn");
            vnp_Params.put("vnp_ReturnUrl", returnUrl);
            vnp_Params.put("vnp_IpAddr", getIpAddress(request));
            
            Calendar cld = Calendar.getInstance(TimeZone.getTimeZone("Etc/GMT+7"));
            SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
            String vnp_CreateDate = formatter.format(cld.getTime());
            vnp_Params.put("vnp_CreateDate", vnp_CreateDate);
            
            cld.add(Calendar.MINUTE, 15);
            String vnp_ExpireDate = formatter.format(cld.getTime());
            vnp_Params.put("vnp_ExpireDate", vnp_ExpireDate);
            
            List<String> fieldNames = new ArrayList<>(vnp_Params.keySet());
            Collections.sort(fieldNames);
            StringBuilder hashData = new StringBuilder();
            StringBuilder query = new StringBuilder();
            Iterator<String> itr = fieldNames.iterator();
            while (itr.hasNext()) {
                String fieldName = itr.next();
                String fieldValue = vnp_Params.get(fieldName);
                if ((fieldValue != null) && (fieldValue.length() > 0)) {
                    hashData.append(fieldName);
                    hashData.append('=');
                    hashData.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
                    query.append(URLEncoder.encode(fieldName, StandardCharsets.US_ASCII.toString()));
                    query.append('=');
                    query.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
                    if (itr.hasNext()) {
                        query.append('&');
                        hashData.append('&');
                    }
                }
            }
            String queryUrl = query.toString();
            String vnp_SecureHash = hmacSHA512(vnp_HashSecret, hashData.toString());
            queryUrl += "&vnp_SecureHash=" + vnp_SecureHash;
            String paymentUrl = vnp_Url + "?" + queryUrl;
            
            System.out.println("✅ Payment URL created successfully");
            System.out.println("🔗 Full URL length: " + paymentUrl.length() + " characters");
            System.out.println("📌 URL (first 200 chars): " + (paymentUrl.length() > 200 ? paymentUrl.substring(0, 200) + "..." : paymentUrl));
            
            return paymentUrl;
        } catch (UnsupportedEncodingException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public static String hmacSHA512(final String key, final String data) {
        try {
            if (key == null || data == null) {
                throw new NullPointerException();
            }
            final Mac hmac512 = Mac.getInstance("HmacSHA512");
            byte[] hmacKeyBytes = key.getBytes();
            final SecretKeySpec secretKey = new SecretKeySpec(hmacKeyBytes, "HmacSHA512");
            hmac512.init(secretKey);
            byte[] dataBytes = data.getBytes(StandardCharsets.UTF_8);
            byte[] result = hmac512.doFinal(dataBytes);
            StringBuilder sb = new StringBuilder(2 * result.length);
            for (byte b : result) {
                sb.append(String.format("%02x", b & 0xff));
            }
            return sb.toString();
        } catch (Exception ex) {
            return "";
        }
    }
    
    public static String getIpAddress(HttpServletRequest request) {
        String ipAdress;
        try {
            ipAdress = request.getHeader("X-FORWARDED-FOR");
            if (ipAdress == null) {
                ipAdress = request.getRemoteAddr();
            }
        } catch (Exception e) {
            ipAdress = "Invalid IP:" + e.getMessage();
        }
        return ipAdress;
    }
    
    /**
     * Tạo return URL động từ request để tránh lỗi code 72
     * Ưu tiên sử dụng URL từ config, nếu không có thì tạo từ request
     */
    private static String buildReturnUrl(HttpServletRequest request) {
        // Nếu có cấu hình trong properties và không phải localhost, dùng config
        if (vnp_ReturnUrl != null && !vnp_ReturnUrl.contains("localhost") && !vnp_ReturnUrl.contains("127.0.0.1")) {
            return vnp_ReturnUrl;
        }
        
        // Tạo URL động từ request
        String scheme = request.getScheme(); // http hoặc https
        String serverName = request.getServerName(); // domain hoặc IP
        int serverPort = request.getServerPort();
        String contextPath = request.getContextPath(); // /HAH-Restaurant
        
        // Kiểm tra nếu là localhost, cần dùng ngrok hoặc URL công khai
        if ("localhost".equals(serverName) || "127.0.0.1".equals(serverName)) {
            // Nếu có cấu hình ngrok URL trong properties, dùng nó
            // Nếu không, cảnh báo và dùng localhost (sẽ bị lỗi code 72 nếu không dùng ngrok)
            System.out.println("⚠️ WARNING: Đang dùng localhost. VNPay không thể gọi về localhost!");
            System.out.println("⚠️ Hãy sử dụng ngrok hoặc cấu hình URL công khai trong vnpay.properties");
            System.out.println("⚠️ Ví dụ: vnpay.returnurl=https://your-ngrok-url.ngrok.io/HAH-Restaurant/vnpay-return");
        }
        
        // Xây dựng URL
        StringBuilder url = new StringBuilder();
        url.append(scheme).append("://").append(serverName);
        
        // Chỉ thêm port nếu không phải port mặc định (80 cho http, 443 cho https)
        if ((scheme.equals("http") && serverPort != 80) || 
            (scheme.equals("https") && serverPort != 443)) {
            url.append(":").append(serverPort);
        }
        
        url.append(contextPath).append("/vnpay-return");
        
        String finalUrl = url.toString();
        System.out.println("🔗 VNPay Return URL: " + finalUrl);
        
        return finalUrl;
    }
    
    public static boolean verifyPayment(Map<String, String> params, String vnp_SecureHash) {
        try {
            String hashSecret = vnp_HashSecret;
            StringBuilder hashData = new StringBuilder();
            List<String> fieldNames = new ArrayList<>(params.keySet());
            Collections.sort(fieldNames);
            
            Iterator<String> itr = fieldNames.iterator();
            while (itr.hasNext()) {
                String fieldName = itr.next();
                String fieldValue = params.get(fieldName);
                // Bỏ qua SecureHash và SecureHashType
                if ((fieldValue != null) && (fieldValue.length() > 0) 
                    && !fieldName.equals("vnp_SecureHash") 
                    && !fieldName.equals("vnp_SecureHashType")) {
                    hashData.append(fieldName);
                    hashData.append('=');
                    // Encode lại giá trị để khớp với hash từ VNPay
                    // VNPay tính hash từ query string đã encode
                    hashData.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
                    if (itr.hasNext()) {
                        hashData.append('&');
                    }
                }
            }
            
            String checkSum = hmacSHA512(hashSecret, hashData.toString());
            boolean isValid = checkSum.equalsIgnoreCase(vnp_SecureHash);
            
            // Log để debug
            System.out.println("=== VNPay Verification ===");
            System.out.println("HashData: " + hashData.toString());
            System.out.println("Expected Hash: " + checkSum);
            System.out.println("Received Hash: " + vnp_SecureHash);
            System.out.println("Is Valid: " + isValid);
            
            return isValid;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}

