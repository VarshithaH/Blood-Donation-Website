<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig, java.text.SimpleDateFormat, java.util.*"%>

<%
    String idParam = request.getParameter("id");
    Integer donorId = null;
    try { donorId = (idParam == null) ? null : Integer.valueOf(idParam.trim()); } catch (Exception e) {}
    String errorMsg = null;

    String name="", phno="", bg="", area="", city="", state="", pincode="", health="N", status="";
    Integer weight=null;
    int totalDonations=0;
    java.sql.Date lastDonation=null;
    String nextEligible="Eligible now";

    SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");

    Connection con = null;
    PreparedStatement pst = null, pst2 = null, pst3 = null;
    ResultSet rs = null, rs2 = null, rs3 = null;

    if (donorId == null || donorId <= 0) {
        errorMsg = "Invalid donor ID.";
    } else {
        try {
            con = new dbconfig().getConnection();

            // --- Donor Basic Info ---
            pst = con.prepareStatement("SELECT * FROM donor WHERE id=?");
            pst.setInt(1, donorId);
            rs = pst.executeQuery();
            if (rs.next()) {
                name = rs.getString("name");
                phno = rs.getString("phno");
                bg = rs.getString("bg");
                weight = rs.getInt("weight");
                area = rs.getString("area");
                city = rs.getString("city");
                state = rs.getString("state");
                pincode = rs.getString("pincode");
                health = rs.getString("health_screened");
                status = rs.getString("status");
            } else {
                errorMsg = "No donor found.";
            }
            rs.close(); pst.close();

            if (errorMsg == null) {
                // --- Donation Summary ---
                pst2 = con.prepareStatement("SELECT COUNT(*) AS total, MAX(donation_date) AS last_date FROM donorhistory WHERE donor_id=?");
                pst2.setInt(1, donorId);
                rs2 = pst2.executeQuery();
                if (rs2.next()) {
                    totalDonations = rs2.getInt("total");
                    lastDonation = rs2.getDate("last_date");
                }

                // Compute next eligible date
                if (lastDonation != null) {
                    Calendar cal = Calendar.getInstance();
                    cal.setTime(new java.util.Date(lastDonation.getTime()));
                    cal.add(Calendar.MONTH, 3);
                    java.util.Date next = cal.getTime();
                    java.util.Date today = new java.util.Date();
                    if (next.after(today))
                        nextEligible = sdf.format(next);
                    else
                        nextEligible = "Eligible now";
                }

                rs2.close(); pst2.close();
            }

        } catch (Exception e) {
            errorMsg = "Error: " + e.getMessage();
        } finally {
            try { if (rs3 != null) rs3.close(); } catch (Exception ig) {}
            try { if (pst3 != null) pst3.close(); } catch (Exception ig) {}
            try { if (rs2 != null) rs2.close(); } catch (Exception ig) {}
            try { if (pst2 != null) pst2.close(); } catch (Exception ig) {}
            try { if (rs != null) rs.close(); } catch (Exception ig) {}
            try { if (pst != null) pst.close(); } catch (Exception ig) {}
            try { if (con != null) con.close(); } catch (Exception ig) {}
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Donor Details</title>
    <jsp:include page="adminheader.jsp" flush="true"/>
    <style>
        body { background:#f8f9fa; margin:0; font-family: Arial,sans-serif; }
        .wrap { width:85%; margin:30px auto; background:#fff; padding:24px; border-radius:8px; box-shadow:0 3px 10px rgba(0,0,0,.1); }
        h2 { color:#d90429; margin-bottom:10px; }
        .grid { display:grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap:10px; }
        .btn { text-decoration:none; padding:8px 12px; color:#fff; border-radius:6px; }
        .btn-green{ background:#38b000; }
        .btn-red{ background:#d90429; }
        .btn-gray{ background:#6c757d; }
        table { width:100%; border-collapse:collapse; margin-top:20px; }
        th, td { border:1px solid #eee; padding:9px; text-align:left; }
        th { background:#d90429; color:#fff; }
        tr:nth-child(even){ background:#fce8ea; }
        .muted{ color:#777; }
    </style>
</head>
<body>
<div class="wrap">
    <% if (errorMsg != null) { %>
        <h2><%= errorMsg %></h2>
    <% } else { %>
        <h2>Donor Details</h2>
        <div class="grid">
            <div><b>Name:</b> <%= name %></div>
            <div><b>Phone:</b> <%= phno %></div>
            <div><b>Blood Group:</b> <%= bg %></div>
            <div><b>Weight:</b> <%= weight %> kg</div>
            <div><b>Health Screened:</b> <%= "Y".equalsIgnoreCase(health)?"Yes":"No" %></div>
            <div><b>Area:</b> <%= area %></div>
            <div><b>City:</b> <%= city %></div>
            <div><b>State:</b> <%= state %></div>
            <div><b>Pincode:</b> <%= pincode %></div>
        </div>

        <hr>
        <h3 style="color:#c00;">Donation Summary</h3>
        <div class="grid">
            <div><b>Total Donations:</b> <%= totalDonations %></div>
            <div><b>Last Donation:</b> <%= (lastDonation==null?"—":sdf.format(lastDonation)) %></div>
            <div><b>Next Eligible:</b> <%= nextEligible %></div>
        </div>

        <hr>
        <h3 style="color:#c00;">Donation History</h3>

        <%
            con = new dbconfig().getConnection();
            pst3 = con.prepareStatement("SELECT donation_date, blood_group, hospital_name, recipient_name, purpose, remarks FROM donorhistory WHERE donor_id=? ORDER BY donation_date DESC");
            pst3.setInt(1, donorId);
            rs3 = pst3.executeQuery();
            boolean hasRows = false;
        %>
        <table>
            <tr>
                <th>Sl.No</th>
                <th>Date</th>
                <th>Blood Group</th>
                <th>Hospital</th>
                <th>Donated To (Purpose)</th>
                <th>Remarks</th>
            </tr>
            <%
                int sl = 0;
                while (rs3.next()) {
                    hasRows = true;
                    String donatedTo = "-";
                    String rec = rs3.getString("recipient_name");
                    String pur = rs3.getString("purpose");
                    if (rec != null && pur != null && !rec.trim().isEmpty() && !pur.trim().isEmpty())
                        donatedTo = rec + " (" + pur + ")";
                    else if (rec != null && !rec.trim().isEmpty())
                        donatedTo = rec;
                    else if (pur != null && !pur.trim().isEmpty())
                        donatedTo = "(" + pur + ")";
            %>
            <tr>
                <td><%= ++sl %></td>
                <td><%= sdf.format(rs3.getDate("donation_date")) %></td>
                <td><%= rs3.getString("blood_group") %></td>
                <td><%= rs3.getString("hospital_name") %></td>
                <td><%= donatedTo %></td>
                <td><%= rs3.getString("remarks") %></td>
            </tr>
            <%
                }
                if (!hasRows) {
            %>
            <tr><td colspan="6" class="muted">No donation records found.</td></tr>
            <%
                }
                rs3.close(); pst3.close(); con.close();
            %>
        </table>

        <br>    
        <a href="updatedonor?id=<%= donorId %>&st=A" class="btn btn-green">Approve</a>
        <a href="updatedonor?id=<%= donorId %>&st=D" class="btn btn-red">Reject</a>
    <% } %>
</div>
    <br>
    <br>
<jsp:include page="footer.jsp" flush="true"/>
</body>
</html>
