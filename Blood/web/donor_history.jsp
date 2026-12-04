<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<%@page import="java.util.Calendar, java.util.Date"%>
<%@page import="java.text.SimpleDateFormat"%>

<%
    // ---- Auth check ----
    Integer donorId = (Integer) session.getAttribute("donor_id");
    if (donorId == null || donorId.intValue() == 0) {
%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Access Required</title>
    <style>
      html, body { height: 100%; margin: 0; }
      body { font-family: Arial, sans-serif; background: #f5f5f5; display: flex; align-items: center; justify-content: center; }
      .center-card { background:#fff; border:1px solid #ddd; border-radius:10px; padding:28px 36px; text-align:center; box-shadow:0 3px 10px rgba(0,0,0,.08); }
      .center-card h3 { margin:0 0 14px; color:#333; }
      .btn { display:inline-block; background:#dc3545; color:#fff; padding:9px 16px; border-radius:6px; text-decoration:none; font-weight:bold; }
      .btn:hover { background:#c82333; }
    </style>
  </head>
  <body>
    <div class="center-card">
      <h3>You are not logged in</h3>
      <a href="regdonor.jsp" class="btn">Register / Login</a>
    </div>
  </body>
</html>
<%
        return;
    }

    // ---- DB handles ----
    Connection con = null;
    PreparedStatement pstDonor = null, pstHist = null, pstLast = null, pstTotal = null;
    ResultSet rsDonor = null, rsHist = null, rsLast = null, rsTotal = null;

    // Info for header/summary
    String dName = "", dBG = "";
    int totalDonations = 0;
    java.sql.Date lastDonationSql = null;
    String nextEligibleText = "Eligible now";

    SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");

    try {
        con = new dbconfig().getConnection();

        // Donor basic info
        pstDonor = con.prepareStatement("SELECT name, bg FROM donor WHERE id=?");
        pstDonor.setInt(1, donorId.intValue());
        rsDonor = pstDonor.executeQuery();
        if (rsDonor.next()) {
            dName = rsDonor.getString("name");
            dBG = rsDonor.getString("bg");
        }
        rsDonor.close();
        pstDonor.close();

        // Total donations
        pstTotal = con.prepareStatement("SELECT COUNT(*) FROM donorhistory WHERE donor_id=?");
        pstTotal.setInt(1, donorId.intValue());
        rsTotal = pstTotal.executeQuery();
        if (rsTotal.next()) totalDonations = rsTotal.getInt(1);
        rsTotal.close();
        pstTotal.close();

        // Last donation date
        pstLast = con.prepareStatement("SELECT MAX(donation_date) AS last_dt FROM donorhistory WHERE donor_id=?");
        pstLast.setInt(1, donorId.intValue());
        rsLast = pstLast.executeQuery();
        if (rsLast.next()) lastDonationSql = rsLast.getDate("last_dt");
        rsLast.close();
        pstLast.close();

        // Next eligible = last + 3 months
        if (lastDonationSql != null) {
            Calendar cal = Calendar.getInstance();
            cal.setTime(new Date(lastDonationSql.getTime()));
            cal.add(Calendar.MONTH, 3);
            Date nextEligible = cal.getTime();
            Date today = new Date();
            if (nextEligible.after(today)) {
                nextEligibleText = String.format("%1$tY-%1$tm-%1$td", nextEligible);
            } else {
                nextEligibleText = "Eligible now";
            }
        }

        // History list (now includes recipient_name + purpose)
        pstHist = con.prepareStatement(
            "SELECT donation_date, blood_group, recipient_name, purpose, hospital_name, remarks " +
            "FROM donorhistory WHERE donor_id=? ORDER BY donation_date DESC, id DESC"
        );
        pstHist.setInt(1, donorId.intValue());
        rsHist = pstHist.executeQuery();

%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Your Donation History</title>
    <%@include file="donorheader.jsp" %>
    <style>
      body { background:#f5f5f5; margin:0; font-family: Arial, sans-serif; }
      .container { width: 85%; margin: 30px auto; }
      h2 { color:#c9302c; text-align:center; margin-bottom: 24px; }
      .card { background:#fff; border:1px solid #ddd; border-radius:8px; margin-bottom:22px; }
      .card-h { background:#dc3545; color:#fff; padding:10px 16px; border-radius:8px 8px 0 0; font-weight:bold; }
      .card-b { padding:14px 16px; }
      table { width:100%; border-collapse: collapse; background:#fff; }
      th, td { border:1px solid #eee; padding:9px; text-align:left; }
      th { background:#dc3545; color:#fff; }
      .muted { color:#777; }
    </style>
  </head>
  <body>
    <div class="container">

      <div class="card">
        <div class="card-h">Your Donation History</div>
        <div class="card-b">
          <%
              boolean any = false;
              int sl = 0;
              while (rsHist.next()) {
                  any = true;
                  java.sql.Date ddt = rsHist.getDate("donation_date");
                  String bg = rsHist.getString("blood_group");
                  String rec = rsHist.getString("recipient_name");
                  String pur = rsHist.getString("purpose");
                  String hosp = rsHist.getString("hospital_name");
                  String rem = rsHist.getString("remarks");

                  String recCol;
                  boolean recEmpty = (rec == null || rec.trim().isEmpty());
                  boolean purEmpty = (pur == null || pur.trim().isEmpty());
                  if (recEmpty && purEmpty) {
                      recCol = "—";
                  } else if (recEmpty) {
                      recCol = "(" + pur.trim() + ")";
                  } else if (purEmpty) {
                      recCol = rec.trim();
                  } else {
                      recCol = rec.trim() + " (" + pur.trim() + ")";
                  }
          %>
          <% if (sl == 0) { %>
          <table>
            <thead>
              <tr>
                <th>Sl.No</th>
                <th>Date</th>
                <th>Blood Group</th>
                <th>Donated To (Purpose)</th>
                <th>Hospital</th>
                <th>Remarks</th>
              </tr>
            </thead>
            <tbody>
          <% } %>
              <tr>
                <td><%= (++sl) %></td>
                <td><%= (ddt == null ? "-" : sdf.format(ddt)) %></td>
                <td><%= (bg == null ? "-" : bg) %></td>
                <td><%= recCol %></td>
                <td><%= (hosp == null || hosp.trim().isEmpty() ? "—" : hosp) %></td>
                <td><%= (rem == null  || rem.trim().isEmpty()  ? "—" : rem) %></td>
              </tr>
          <%
              } // end while

              if (sl > 0) {
          %>
            </tbody>
          </table>
          <%
              } else {
          %>
          <p class="muted">No donation entries found yet.</p>
          <%
              }
          %>
        </div>
      </div>

    </div>
    <%@include file="footer.jsp" %>
  </body>
</html>
<%
    } catch (Exception e) {
        out.println("<h3 style='color:#b00020;text-align:center;margin-top:20px;'>Error: " + e.getMessage() + "</h3>");
    } finally {
        try { if (rsHist != null) rsHist.close(); } catch (Exception ig) {}
        try { if (pstHist != null) pstHist.close(); } catch (Exception ig) {}
        try { if (con != null) con.close(); } catch (Exception ig) {}
    }
%>
