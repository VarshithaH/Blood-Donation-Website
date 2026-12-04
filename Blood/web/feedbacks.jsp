<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<%@page import="java.text.SimpleDateFormat"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Community Feedback</title>
    <jsp:include page="adminheader.jsp" flush="true"/>
    <style>
        body { background:#f8f9fa; margin:0; font-family: Arial, sans-serif; }
        .wrap { width: 92%; max-width: 1100px; margin: 26px auto 40px; }
        h2 { text-align:center; color:#d90429; text-transform:uppercase; margin-bottom: 18px; }
        .topbar {
            display:flex; gap:10px; flex-wrap:wrap;
            align-items:center; justify-content:space-between; margin: 10px 0 18px;
        }
        .btn {
            text-decoration:none; padding:8px 12px; border-radius:6px; display:inline-block; font-weight:600;
        }
        .btn-danger { background:#d90429; color:#fff; }
        .btn-outline { border:1px solid #d90429; color:#d90429; background:#fff; }
        .grid {
            display:grid; gap:12px;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
        }
        .card {
            background:#fff; border:1px solid #e9ecef; border-radius:10px; padding:14px 16px;
            box-shadow:0 2px 8px rgba(0,0,0,.05);
        }
        .meta { color:#666; font-size:.92em; margin-bottom:6px; }
        .msg  { color:#222; white-space:pre-wrap; line-height:1.55; }
        .empty { text-align:center; color:#777; padding:28px 10px; }
    </style>
</head>
<body>
<div class="wrap">
    <h2>What People Are Saying</h2>

    <div class="topbar">
        <div class="meta">Recent feedback from our users and donors</div>
        </div>

    <div class="grid">
        <%
            Connection con = null;
            PreparedStatement pst = null;
            ResultSet rs = null;

            boolean hasData = false;
            SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy HH:mm");

            try {
                con = new dbconfig().getConnection();

                String sqlTry = "SELECT id, name, message, created_at FROM contact_message ORDER BY created_at DESC, id DESC";
                try {
                    pst = con.prepareStatement(sqlTry);
                    rs = pst.executeQuery();
                } catch (SQLException e1) {
                    // Fallback if created_at column doesn't exist
                    if (pst != null) try { pst.close(); } catch(Exception ig){}
                    String sqlFallback = "SELECT id, name, message FROM contact_message ORDER BY id DESC";
                    pst = con.prepareStatement(sqlFallback);
                    rs = pst.executeQuery();
                }

                while (rs.next()) {
                    hasData = true;
                    String nm = rs.getString("name");
                    String msg = rs.getString("message");
                    java.sql.Timestamp ts = null;
                    try { ts = rs.getTimestamp("created_at"); } catch (Exception ig) {}
        %>
        <div class="card">
            <div class="meta">
                <strong style="color: royalblue; font-size: 20px;"><%= (nm==null||nm.trim().isEmpty()) ? "Anonymous" : nm %></strong>
                &nbsp;&middot;&nbsp;
                <%= (ts==null ? "—" : sdf.format(ts)) %>
            </div>
            <div class="msg"><%= (msg==null ? "" : msg) %></div>
        </div>
        <%
                } // while
            } catch (Exception e) {
        %>
        <div class="card" style="grid-column:1 / -1; color:#b00020;">
            Error loading feedback: <%= e.getMessage() %>
        </div>
        <%
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception ig) {}
                try { if (pst != null) pst.close(); } catch (Exception ig) {}
                try { if (con != null) con.close(); } catch (Exception ig) {}
            }
        %>
    </div>

    <% if (!hasData) { %>
    <div class="empty">
        No feedback yet. Be the first to share your thoughts!<br><br>
        <a class="btn btn-outline" href="contact.jsp">Write Feedback</a>
    </div>
    <% } %>
</div>
    <br>
    <br>
    <br>
    <br>
    <br>
<jsp:include page="footer.jsp" flush="true"/>
</body>
</html>
