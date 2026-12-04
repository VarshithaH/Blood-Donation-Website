<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Accepted Donors</title>
        <%@include file="adminheader.jsp" %>
    <br>
    <style>
        body { font-family: Arial, sans-serif; background:#f8f9fa; margin:0; }
        main { flex:1; width:90%; max-width:900px; margin:40px auto; text-align:center; }
        h2 { color:#198754; text-transform:uppercase; margin-bottom:25px; font-family:cursive; }
        table { width:100%; border-collapse:collapse; background:#fff; box-shadow:0 4px 15px rgba(0,0,0,.1); border-radius:8px; overflow:hidden; }
        th, td { padding:12px; text-align:center; border:1px solid #eee; }
        th { background:#198754; color:#fff; letter-spacing:1px; }
        tr:nth-child(even){ background:#eaf8ec; } tr:hover{ background:#d4f3d8; transition:.3s; }
        a { text-decoration:none; padding:6px 10px; font-size:14px; border-radius:4px; color:blueviolet; }
        a[href*="st=D"]{ background:#d90429; } a:hover{ opacity:.8; }
        .tag{ padding:4px 8px; border-radius:10px; font-size:12px; color:#fff; background:#6c757d; }
        .tag.y{ background:#28a745; } .tag.n{ background:#dc3545; }
    </style>
</head>
<body>

<main>
    <h2>Accepted Donors (Health Screened)</h2>
    
    <br>
    <% int sl = 0; %>

    <table>
        <tr>
            <th>Sl.No</th>
            <th>Name</th>
            <th>Phone</th>
            <th>Age</th>
            <th>Weight</th>
            <th>Blood Group</th>
            <th>Health Screened</th>
            <th>Details</th>
            <th>Action</th>
            
        </tr>

        <%
            Connection con = null;
            PreparedStatement pst = null;
            ResultSet rs = null;
            try {
                con = new dbconfig().getConnection();
                // Show only accepted & screened donors; compute age from birth_date
                String sql
                        = "SELECT id, name, phno, bg, weight, "
                        + "       COALESCE(health_screened,'N') AS hs, "
                        + "       TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age_years "
                        + "FROM donor "
                        + "WHERE status='A' AND COALESCE(health_screened,'N')='Y' "
                        + "ORDER BY id DESC";
                pst = con.prepareStatement(sql);
                rs = pst.executeQuery();

                boolean hasData = false;
                while (rs.next()) {
                    hasData = true;
                    sl++;
                    String hs = rs.getString("hs");
        %>
        <tr>
            <td><%= sl%></td>
            <td>
                <%= rs.getString("name")%>
            </td>
                

            <td><%= rs.getString("phno")%></td>
            <td><%= rs.getInt("age_years")%></td>
            <td><%= rs.getInt("weight")%></td>
            <td><%= rs.getString("bg")%></td>
            <td>
                <span class="tag <%= "Y".equalsIgnoreCase(hs) ? "y" : "n"%>">
                    <%= "Y".equalsIgnoreCase(hs) ? "Yes" : "No"%>
                </span>
            </td>
            <td>
                <a href="admin_viewdonor.jsp?id=<%= rs.getInt("id")%>">Details
                </a>
            </td>
            <td>
                <a href="updatedonor?id=<%= rs.getInt("id")%>&st=D">Reject</a>
            </td>
        </tr>
        <%
            }
            if (!hasData) {
        %>
        <tr>
            <td colspan="8" style="text-align:center; color:#777; font-style:italic;">
                No accepted screened donors yet.
            </td>
        </tr>
        <%
            }
        } catch (Exception e) {
        %>
        <tr><td colspan="8" style="color:#d00;">Error: <%= e.getMessage()%></td></tr>
        <%
            } finally {
                try {
                    if (rs != null) {
                        rs.close();
                    }
                } catch (Exception ig) {
                }
                try {
                    if (pst != null) {
                        pst.close();
                    }
                } catch (Exception ig) {
                }
                try {
                    if (con != null) {
                        con.close();
                    }
                } catch (Exception ig) {
                }
            }
        %>
    </table>
</main>

<br><br><br><br>
<%@include file="footer.jsp" %>
</body>
</html>
