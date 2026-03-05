<%@page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
        <%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
            <%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>${product != null ? product.name : 'Chi tiết món ăn'} | HAH Restaurant</title>
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
                    <link rel="stylesheet"
                        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
                    <style>
                        body {
                            background: linear-gradient(135deg, #0a0a0a 0%, #1a1a2e 50%, #16213e 100%);
                            color: white;
                            padding-top: 80px;
                            min-height: 100vh;
                        }

                        .product-detail-container {
                            max-width: 1400px;
                            margin: 0 auto;
                            padding: 40px 20px;
                            min-height: calc(100vh - 200px);
                        }

                        /* ===== TWO COLUMN LAYOUT ===== */
                        .product-layout {
                            display: grid;
                            grid-template-columns: 450px 1fr;
                            gap: 50px;
                            align-items: start;
                        }

                        /* ===== LEFT COLUMN - Product Info ===== */
                        .product-left {
                            position: sticky;
                            top: 100px;
                        }

                        .product-card {
                            background: rgba(255, 255, 255, 0.05);
                            backdrop-filter: blur(20px);
                            border-radius: 24px;
                            border: 1px solid rgba(255, 255, 255, 0.1);
                            overflow: hidden;
                            box-shadow: 0 25px 50px rgba(0, 0, 0, 0.5);
                        }

                        .product-image-wrapper {
                            position: relative;
                            width: 100%;
                            height: 350px;
                            overflow: hidden;
                        }

                        .product-image {
                            width: 100%;
                            height: 100%;
                            object-fit: cover;
                            transition: transform 0.5s ease;
                        }

                        .product-card:hover .product-image {
                            transform: scale(1.05);
                        }

                        .product-badge {
                            position: absolute;
                            top: 15px;
                            left: 15px;
                            background: linear-gradient(135deg, #ffc107, #ff9800);
                            color: #111;
                            padding: 8px 16px;
                            border-radius: 30px;
                            font-size: 12px;
                            font-weight: 700;
                            text-transform: uppercase;
                            letter-spacing: 1px;
                            box-shadow: 0 4px 15px rgba(255, 193, 7, 0.4);
                        }

                        .product-info {
                            padding: 30px;
                        }

                        .product-category {
                            color: #ffc107;
                            font-size: 13px;
                            font-weight: 600;
                            text-transform: uppercase;
                            letter-spacing: 2px;
                            margin-bottom: 10px;
                            display: flex;
                            align-items: center;
                            gap: 8px;
                        }

                        .product-category i {
                            font-size: 14px;
                        }

                        .product-name {
                            font-size: 28px;
                            color: #fff;
                            font-weight: 700;
                            margin-bottom: 20px;
                            line-height: 1.3;
                        }

                        .product-description-short {
                            color: #a0a0a0;
                            font-size: 15px;
                            line-height: 1.6;
                            margin-bottom: 25px;
                        }

                        .price-section {
                            background: linear-gradient(135deg, rgba(255, 193, 7, 0.2) 0%, rgba(255, 152, 0, 0.1) 100%);
                            border-radius: 16px;
                            padding: 20px;
                            margin-bottom: 25px;
                            border: 1px solid rgba(255, 193, 7, 0.3);
                        }

                        .price-label {
                            font-size: 13px;
                            color: #888;
                            text-transform: uppercase;
                            letter-spacing: 1px;
                            margin-bottom: 5px;
                        }

                        .product-price {
                            font-size: 36px;
                            color: #ffc107;
                            font-weight: 800;
                            display: flex;
                            align-items: baseline;
                            gap: 5px;
                        }

                        .product-price .currency {
                            font-size: 20px;
                            font-weight: 600;
                            color: #ffb300;
                        }

                        /* Action Buttons in Card */
                        .card-actions {
                            display: flex;
                            flex-direction: column;
                            gap: 12px;
                        }

                        .btn-add-cart {
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            gap: 10px;
                            padding: 16px 24px;
                            background: linear-gradient(135deg, #ffc107, #ff9800);
                            color: #111;
                            border: none;
                            border-radius: 12px;
                            font-size: 16px;
                            font-weight: 700;
                            cursor: pointer;
                            transition: all 0.3s ease;
                            text-decoration: none;
                        }

                        .btn-add-cart:hover {
                            transform: translateY(-3px);
                            box-shadow: 0 10px 30px rgba(255, 193, 7, 0.4);
                        }

                        .btn-add-cart i {
                            font-size: 18px;
                        }

                        .btn-secondary {
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            gap: 10px;
                            padding: 14px 24px;
                            background: rgba(255, 255, 255, 0.08);
                            color: #fff;
                            border: 1px solid rgba(255, 255, 255, 0.2);
                            border-radius: 12px;
                            font-size: 15px;
                            font-weight: 600;
                            cursor: pointer;
                            transition: all 0.3s ease;
                            text-decoration: none;
                        }

                        .btn-secondary:hover {
                            background: rgba(255, 255, 255, 0.15);
                            border-color: rgba(255, 255, 255, 0.4);
                            transform: translateY(-2px);
                        }

                        /* ===== RIGHT COLUMN - Content ===== */
                        .product-right {
                            min-height: 500px;
                        }

                        .content-header {
                            margin-bottom: 30px;
                            padding-bottom: 20px;
                            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
                        }

                        .content-header h2 {
                            font-size: 32px;
                            color: #fff;
                            font-weight: 700;
                            margin-bottom: 10px;
                            display: flex;
                            align-items: center;
                            gap: 12px;
                        }

                        .content-header h2 i {
                            color: #ffc107;
                            font-size: 28px;
                        }

                        .content-header p {
                            color: #888;
                            font-size: 15px;
                        }

                        .post-content {
                            line-height: 1.9;
                            color: #d0d0d0;
                            font-size: 16px;
                            background: rgba(255, 255, 255, 0.03);
                            border-radius: 20px;
                            padding: 40px;
                            border: 1px solid rgba(255, 255, 255, 0.08);
                        }

                        .post-content img {
                            max-width: 100%;
                            height: auto;
                            border-radius: 12px;
                            margin: 25px 0;
                            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
                        }

                        .post-content>img:first-child {
                            display: none;
                        }

                        .post-content p {
                            margin-bottom: 18px;
                            color: #d0d0d0;
                        }

                        .post-content h1,
                        .post-content h2,
                        .post-content h3,
                        .post-content h4 {
                            margin-top: 35px;
                            margin-bottom: 18px;
                            color: #fff;
                            font-weight: 600;
                        }

                        .post-content h1 {
                            font-size: 28px;
                            margin-top: 0;
                        }

                        .post-content h2 {
                            font-size: 24px;
                        }

                        .post-content h3 {
                            font-size: 20px;
                        }

                        .post-content ul,
                        .post-content ol {
                            margin: 18px 0;
                            padding-left: 25px;
                            color: #d0d0d0;
                        }

                        .post-content li {
                            margin-bottom: 10px;
                        }

                        .post-content strong {
                            color: #ffc107;
                            font-weight: 600;
                        }

                        .post-content blockquote {
                            border-left: 4px solid #ffc107;
                            padding: 15px 20px;
                            margin: 20px 0;
                            background: rgba(255, 193, 7, 0.08);
                            border-radius: 0 12px 12px 0;
                            color: #ccc;
                            font-style: italic;
                        }

                        .post-content table {
                            width: 100%;
                            border-collapse: collapse;
                            margin: 20px 0;
                            border-radius: 12px;
                            overflow: hidden;
                        }

                        .post-content table td,
                        .post-content table th {
                            border: 1px solid rgba(255, 255, 255, 0.15);
                            padding: 12px 15px;
                            color: #d0d0d0;
                        }

                        .post-content table th {
                            background: rgba(255, 193, 7, 0.2);
                            color: #ffc107;
                            font-weight: 600;
                        }

                        /* No Post Message */
                        .no-post-message {
                            text-align: center;
                            padding: 60px 40px;
                            background: rgba(255, 193, 7, 0.08);
                            border: 2px dashed rgba(255, 193, 7, 0.3);
                            border-radius: 20px;
                        }

                        .no-post-message i {
                            font-size: 60px;
                            color: #ffc107;
                            margin-bottom: 20px;
                            opacity: 0.8;
                        }

                        .no-post-message h2 {
                            color: #ffc107;
                            margin-bottom: 12px;
                            font-size: 24px;
                        }

                        .no-post-message p {
                            color: #888;
                            font-size: 16px;
                            line-height: 1.6;
                        }

                        /* Error Message */
                        .error-container {
                            text-align: center;
                            padding: 100px 40px;
                        }

                        .error-container i {
                            font-size: 80px;
                            color: #ff5252;
                            margin-bottom: 25px;
                        }

                        .error-container h2 {
                            color: #ff5252;
                            margin-bottom: 15px;
                            font-size: 28px;
                        }

                        .error-container p {
                            color: #888;
                            font-size: 18px;
                            margin-bottom: 30px;
                        }

                        .back-button {
                            display: inline-flex;
                            align-items: center;
                            gap: 10px;
                            padding: 14px 30px;
                            background: #ffc107;
                            color: #111;
                            text-decoration: none;
                            border-radius: 10px;
                            transition: all 0.3s;
                            font-weight: 600;
                            font-size: 15px;
                        }

                        .back-button:hover {
                            background: #ffb300;
                            transform: translateY(-2px);
                            box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
                        }

                        /* Responsive Design */
                        @media (max-width: 1024px) {
                            .product-layout {
                                grid-template-columns: 380px 1fr;
                                gap: 30px;
                            }
                        }

                        @media (max-width: 900px) {
                            .product-layout {
                                grid-template-columns: 1fr;
                                gap: 30px;
                            }

                            .product-left {
                                position: static;
                            }

                            .product-card {
                                max-width: 500px;
                                margin: 0 auto;
                            }
                        }

                        @media (max-width: 600px) {
                            .product-detail-container {
                                padding: 20px 15px;
                            }

                            .product-name {
                                font-size: 24px;
                            }

                            .product-price {
                                font-size: 30px;
                            }

                            .post-content {
                                padding: 25px;
                                font-size: 15px;
                            }

                            .content-header h2 {
                                font-size: 24px;
                            }
                        }
                    </style>
                </head>

                <body>
                    <jsp:include page="header.jsp" />

                    <div class="product-detail-container">
                        <c:choose>
                            <c:when test="${not empty error}">
                                <div class="error-container">
                                    <i class="fa fa-exclamation-triangle"></i>
                                    <h2>Lỗi</h2>
                                    <p>${error}</p>
                                    <a href="home" class="back-button">
                                        <i class="fa fa-arrow-left"></i> Về trang chủ
                                    </a>
                                </div>
                            </c:when>
                            <c:when test="${not empty product}">
                                <!-- Two Column Layout -->
                                <div class="product-layout">
                                    <!-- LEFT COLUMN - Product Card -->
                                    <div class="product-left">
                                        <div class="product-card">
                                            <!-- Product Image -->
                                            <div class="product-image-wrapper">
                                                <span class="product-badge">
                                                    <i class="fa fa-fire"></i> Hot
                                                </span>
                                                <c:choose>
                                                    <c:when test="${not empty post && not empty post.featuredImage}">
                                                        <img src="${post.featuredImage}" alt="${product.name}"
                                                            class="product-image">
                                                    </c:when>
                                                    <c:when test="${not empty product.imageUrl}">
                                                        <c:choose>
                                                            <c:when
                                                                test="${fn:startsWith(product.imageUrl, 'http://') || fn:startsWith(product.imageUrl, 'https://')}">
                                                                <img src="${product.imageUrl}" alt="${product.name}"
                                                                    class="product-image">
                                                            </c:when>
                                                            <c:when test="${fn:startsWith(product.imageUrl, '/')}">
                                                                <img src="${pageContext.request.contextPath}${product.imageUrl}"
                                                                    alt="${product.name}" class="product-image">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <img src="${pageContext.request.contextPath}/${product.imageUrl}"
                                                                    alt="${product.name}" class="product-image">
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <img src="${pageContext.request.contextPath}/images/default-food.jpg"
                                                            alt="${product.name}" class="product-image">
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>

                                            <!-- Product Info -->
                                            <div class="product-info">
                                                <div class="product-category">
                                                    <i class="fa fa-utensils"></i>
                                                    ${not empty product.categoryName ? product.categoryName : 'Món ăn'}
                                                </div>
                                                <h1 class="product-name">${product.name}</h1>

                                                <c:if test="${not empty product.description}">
                                                    <p class="product-description-short">${product.description}</p>
                                                </c:if>

                                                <!-- Price Section -->
                                                <div class="price-section">
                                                    <div class="price-label">Giá bán</div>
                                                    <div class="product-price">
                                                        <fmt:formatNumber value="${product.price}" type="number"
                                                            minFractionDigits="0" />
                                                        <span class="currency">đ</span>
                                                    </div>
                                                </div>

                                                <!-- Action Buttons -->
                                                <div class="card-actions">
                                                    <a href="reservation" class="btn-add-cart">
                                                        <i class="fa fa-calendar-check"></i>
                                                        Đặt bàn & gọi món ngay
                                                    </a>
                                                    <a href="menu" class="btn-secondary">
                                                        <i class="fa fa-utensils"></i>
                                                        Xem thực đơn
                                                    </a>
                                                    <a href="home" class="btn-secondary">
                                                        <i class="fa fa-arrow-left"></i>
                                                        Về trang chủ
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- RIGHT COLUMN - Content -->
                                    <div class="product-right">
                                        <div class="content-header">
                                            <h2>
                                                <i class="fa fa-book-open"></i>
                                                Thông tin chi tiết
                                            </h2>
                                            <p>Khám phá hương vị và câu chuyện đằng sau món ăn</p>
                                        </div>

                                        <c:choose>
                                            <c:when test="${not empty post}">
                                                <!-- Hiển thị bài viết nếu có -->
                                                <div class="post-content">
                                                    ${post.content}
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <!-- Hiển thị thông báo nếu chưa có bài viết -->
                                                <div class="no-post-message">
                                                    <i class="fa fa-info-circle"></i>
                                                    <h2>Nội dung đang được cập nhật</h2>
                                                    <p>Chúng tôi đang hoàn thiện thông tin chi tiết cho món ăn này. Hãy
                                                        quay lại sau để khám phá thêm nhé!</p>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="error-container">
                                    <i class="fa fa-exclamation-triangle"></i>
                                    <h2>Không tìm thấy món ăn</h2>
                                    <p>Món ăn bạn đang tìm không tồn tại hoặc đã bị xóa.</p>
                                    <a href="home" class="back-button">
                                        <i class="fa fa-arrow-left"></i> Về trang chủ
                                    </a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <jsp:include page="includes/footer.jsp" />
                </body>

                </html>