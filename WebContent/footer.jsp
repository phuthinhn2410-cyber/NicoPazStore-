<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<style>
    .nr-footer {
        background: #0a0a0a;
        color: #f4f4f5;
        padding: 72px 48px 34px;
        margin-top: 0;
        border-top: 1px solid #27272a;
    }
    .nr-footer-grid {
        max-width: 1360px;
        margin: 0 auto;
        display: grid;
        grid-template-columns: 2fr 1fr 1fr 1.6fr;
        gap: 44px;
        padding-bottom: 48px;
        border-bottom: 1px solid #27272a;
    }
    .nr-footer-logo {
        font-size: 24px;
        font-weight: 800;
        letter-spacing: 5px;
        text-transform: uppercase;
        margin: 0 0 16px;
        color: #ffffff;
    }
    .nr-footer-col h4 {
        font-size: 11.5px;
        font-weight: 800;
        letter-spacing: 2px;
        text-transform: uppercase;
        margin: 0 0 18px;
        color: #ffffff;
    }
    .nr-footer-col p, .nr-footer-col a {
        color: #a1a1aa;
        font-size: 13.5px;
        line-height: 1.9;
        text-decoration: none;
        display: block;
        transition: color 0.18s;
    }
    .nr-footer-col a:hover { color: #ffffff; }
    .nr-newsletter {
        display: flex;
        border-bottom: 1px solid #52525b;
        padding-bottom: 6px;
        margin-top: 14px;
    }
    .nr-newsletter input {
        flex: 1;
        background: transparent;
        border: none;
        color: #ffffff;
        font-size: 13px;
        outline: none;
        font-family: inherit;
    }
    .nr-newsletter button {
        background: #ffffff;
        color: #0a0a0a;
        border: none;
        padding: 7px 14px;
        font-size: 11px;
        font-weight: 800;
        letter-spacing: 1.2px;
        text-transform: uppercase;
        cursor: pointer;
        font-family: inherit;
    }
    .nr-footer-bottom {
        max-width: 1360px;
        margin: 26px auto 0;
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 11px;
        color: #71717a;
        letter-spacing: 1.4px;
        text-transform: uppercase;
    }
    @media (max-width: 900px) {
        .nr-footer { padding: 52px 22px 26px; }
        .nr-footer-grid { grid-template-columns: 1fr 1fr; gap: 28px; }
        .nr-footer-bottom { flex-direction: column; gap: 8px; text-align: center; }
    }
    @media (max-width: 560px) {
        .nr-footer-grid { grid-template-columns: 1fr; }
    }
</style>

<footer class="nr-footer">
    <div class="nr-footer-grid">
        <div class="nr-footer-col">
            <div class="nr-footer-logo" style="display:inline-flex; align-items:center; margin-left:-16px;">
                <img src="https://bizweb.dktcdn.net/100/493/598/themes/946486/assets/logo.png?1791799700011" alt="LENINN" style="height:48px; width:auto; display:block; object-fit:contain; filter:invert(1) contrast(1.4); mix-blend-mode:screen;" loading="lazy" decoding="async" />
            </div>
            <p>Local Brand Streetwear đương đại — tối giản trong đường cắt, chất liệu cotton heavyweight tuyển chọn và tinh thần đường phố không giới hạn.</p>
            <p>Flagship Store: 54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng</p>
        </div>

        <div class="nr-footer-col">
            <h4>Cửa Hàng</h4>
            <a href="ShopServlet">Tất cả sản phẩm</a>
            <a href="ShopServlet?collection=Áo+Thun">Áo Thun (Boxy / Wash)</a>
            <a href="ShopServlet?collection=Baby+Tee">Baby Tee</a>
            <a href="ShopServlet?collection=Hoodie+%26+Jacket">Hoodie &amp; Jacket</a>
            <a href="ShopServlet?collection=Quần">Quần Cargo &amp; Denim</a>
            <a href="ShopServlet?collection=Phụ+Kiện">Phụ Kiện Streetwear</a>
        </div>

        <div class="nr-footer-col">
            <h4>Khách Hàng</h4>
            <a href="OrderServlet">Tra cứu đơn hàng</a>
            <a href="WishlistServlet">Sản phẩm yêu thích</a>
            <a href="cart.jsp">Giỏ hàng &amp; Voucher</a>
            <a href="login.jsp">Đăng nhập thành viên</a>
            <a href="javascript:void(0)" onclick="alert('LENINN® hỗ trợ đổi size miễn phí trong 7 ngày với sản phẩm còn nguyên tem mác!');">Chính sách đổi size 7 ngày</a>
        </div>

        <div class="nr-footer-col">
            <h4>LENINN&reg; Club</h4>
            <p>Đăng ký email để nhận thông báo sớm nhất mỗi lần Restock &amp; Drop giới hạn.</p>
            <form class="nr-newsletter" onsubmit="event.preventDefault(); alert('Đăng ký LENINN® Club thành công! Nhập mã NOIR10 để giảm 10% đơn đầu tiên.');">
                <input type="email" placeholder="Email của bạn..." required />
                <button type="submit">Join</button>
            </form>
        </div>
    </div>

    <div class="nr-footer-bottom">
        <span>&copy; 2026 LENINN&reg; STUDIO VIETNAM. ALL RIGHTS RESERVED.</span>
        <span>LOCAL STREETWEAR &bull; BORN FOR THE STREETS</span>
    </div>
</footer>
