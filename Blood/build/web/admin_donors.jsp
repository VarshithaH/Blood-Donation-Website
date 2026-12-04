<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Donor Requests</title>
    <jsp:include page="adminheader.jsp" flush="true"/>
    <style>
        body { background:#f8f9fa; margin:0; font-family: Arial, sans-serif; }
        main { width: 90%; max-width: 980px; margin: 30px auto; }
        h2 { text-align:center; color:#d90429; text-transform:uppercase; margin-bottom: 18px; }
        table { width:100%; border-collapse:collapse; background:#fff; box-shadow: 0 4px 15px rgba(0,0,0,.1); border-radius:8px; overflow:hidden; }
        th,td { padding:12px; text-align:center; border:1px solid #eee; }
        th { background:#d90429; color:#fff; letter-spacing:.5px; }
        tr:nth-child(even){ background:#fce8ea; }
        tr:hover{ background:#ffe8eb; transition:.3s; }
        .btn { text-decoration:none; padding:6px 10px; font-size:14px; border-radius:4px; display:inline-block; }
        .btn-green { background:#38b000; color:#fff; }
        .btn-red { background:#d90429; color:#fff; }
        .btn-blue { background:#007bff; color:#fff; }
        .muted { color:#777; font-style: italic; }
    </style>
</head>
<body>
<main>
    <h2>Pending Donor Requests</h2>
    <br>
    <table>
        <tr>
            <th>Sl.No</th>
            <th>Name</th>
            <th>Blood Group</th>
            <th>Phone</th>
            <th>Health Screened</th>
            <th>Actions</th>
        </tr>

        <%
            Connection con = null;
            PreparedStatement pst = null;
            ResultSet rs = null;
            int sl = 0;
            boolean hasData = false;

            try {
                con = new dbconfig().getConnection();
                pst = con.prepareStatement("SELECT * FROM donor WHERE status='P' ORDER BY id DESC");
                rs = pst.executeQuery();

                while (rs.next()) {
                    hasData = true;
                    sl++;
                    String hs = rs.getString("health_screened");
                    String hsText = "Y".equalsIgnoreCase(hs) ? "Yes" : "No";
        %>
        <tr>
            <td><%= sl %></td>
            <td><%= rs.getString("name") %></td>
            <td><%= rs.getString("bg") %></td>
            <td><%= rs.getString("phno") %></td>
            <td><%= hsText %></td>
            <td>
                <a class="btn btn-blue" href="admin_viewdonor.jsp?id=<%= rs.getInt("id") %>">Details</a>
                &nbsp;
            </td>
        </tr>
        <%
                }
                if (!hasData) {
        %>
        <tr><td colspan="6" class="muted">No pending donor requests found.</td></tr>
        <%
                }
            } catch (Exception e) {
        %>
        <tr><td colspan="6" style="color:#d00;">Error: <%= e.getMessage() %></td></tr>
        <%
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception ig) {}
                try { if (pst != null) pst.close(); } catch (Exception ig) {}
                try { if (con != null) con.close(); } catch (Exception ig) {}
            }
        %>
    </table>
</main>
        <br>
        <br>
<jsp:include page="footer.jsp" flush="true"/>
</body>
</html>
