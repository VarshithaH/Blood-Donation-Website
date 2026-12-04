<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>

<%
    String bg = request.getParameter("bg");
    String error = null;

    Connection con = null;
    PreparedStatement pst = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Donors – Blood Group</title>
    <jsp:include page="adminheader.jsp" flush="true"/>
    <style>
        body { background:#f8f9fa; margin:0; font-family: Arial, sans-serif; }
        .wrap { width: 90%; max-width: 1000px; margin: 24px auto 36px; }
        h2 { color:#d90429; text-transform:uppercase; margin-bottom: 18px; text-align:center; }
        .toolbar { display:flex; gap:10px; justify-content:center; margin-bottom:14px; }
        .btn { text-decoration:none; padding:8px 12px; border-radius:6px; display:inline-block; color:#fff; }
        .btn-grey{ background:#6c757d; }
        .btn-blue{ background:#0d6efd; }
        table{ width:100%; border-collapse:collapse; background:#fff; box-shadow: 0 4px 15px rgba(0,0,0,.1); border-radius:8px; overflow:hidden; }
        th,td{ padding:12px; text-align:center; border:1px solid #eee; }
        th{ background:#d90429; color:#fff; letter-spacing: .5px; }
        tr:nth-child(even){ background:#fce8ea; }
        tr:hover{ background:#ffe8eb; transition:.3s; }
        .muted { color:#777; font-style:italic; padding:16px; }
        .badge { display:inline-block; padding:4px 8px; border-radius:12px; font-size:12px; color:#fff; }
        .badge-A{ background:#28a745; } /* Approved */
        .badge-D{ background:#6c757d; } /* Rejected */
        .badge-P{ background:#ffc107; color:#000; } /* Pending */
    </style>
</head>
<body>
<div class="wrap">
<%
    if (bg == null || bg.trim().length() == 0) {
%>
    <div class="muted">No blood group specified. Go back to the dashboard.</div>
    <div class="toolbar">
        <a class="btn btn-grey" href="admin_stats.jsp">Back to Dashboard</a>
    </div>
<%
    } else {
        try {
            con = new dbconfig().getConnection();
            pst = con.prepareStatement(
                "SELECT id, name, phno, city, state, weight, status, COALESCE(health_screened,'N') AS hs " +
                "FROM donor WHERE bg = ? ORDER BY name"
            );
            pst.setString(1, bg);
            rs = pst.executeQuery();

%>
    <h2>Donors – Blood Group <%= bg %></h2>
    <table>
        <tr>
            <th>Sl.No</th>
            <th>Name</th>
            <th>Phone</th>
            <th>City</th>
            <th>Weight</th>
            <th>Status</th>
            <th>Health Screened</th>
            <th>Action</th>
        </tr>
        <%
            int sl = 0;
            boolean any = false;
            while (rs.next()) {
                any = true;
                String st = rs.getString("status");
                String badgeClass = "badge-P";
                String statusText = "Pending";
                if ("A".equalsIgnoreCase(st)) { badgeClass = "badge-A"; statusText = "Approved"; }
                else if ("D".equalsIgnoreCase(st)) { badgeClass = "badge-D"; statusText = "Rejected"; }

                String hs = rs.getString("hs");
                String hsText = "Y".equalsIgnoreCase(hs) ? "Yes" : "No";
        %>
        <tr>
            <td><%= (++sl) %></td>
            <td><%= rs.getString("name") %></td>
            <td><%= rs.getString("phno") %></td>
            <td><%= rs.getString("city") %></td>
            <td><%= rs.getInt("weight") %> kg</td>
            <td><span class="badge <%= badgeClass %>"><%= statusText %></span></td>
            <td><%= hsText %></td>
            <td>
                <!-- Jump to the same detailed page you already use -->
                <a class="btn btn-blue" href="admin_viewdonor.jsp?id=<%= rs.getInt("id") %>">View Details</a>
            </td>
        </tr>
        <%
            } // while
            if (!any) {
        %>
        <tr><td colspan="8" class="muted">No donors found for this blood group.</td></tr>
        <% } %>
    </table>
<%
        } catch (Exception e) {
%>
    <div class="muted" style="color:#d00;">Error: <%= e.getMessage() %></div>
<%
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ig) {}
            try { if (pst != null) pst.close(); } catch (Exception ig) {}
            try { if (con != null) con.close(); } catch (Exception ig) {}
        }
    } // end else bg provided
%>
</div>
<br>
<br>
<br>
<br>
<jsp:include page="footer.jsp" flush="true"/>
</body>
</html>
