<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig, java.util.*, java.text.*"%>

<%
    Connection con = null;
    PreparedStatement pst = null;
    ResultSet rs = null;

    int totalDonors = 0, approved = 0, pending = 0, rejected = 0, eligibleCount = 0;

    int[] monthly = new int[12];

    Calendar now = Calendar.getInstance();
    int thisYear = now.get(Calendar.YEAR);
    int thisMonth = now.get(Calendar.MONTH) + 1;  // 1..12
    int daysInMonth = now.getActualMaximum(Calendar.DAY_OF_MONTH);
    int[] daily = new int[daysInMonth];

    try {
        con = new dbconfig().getConnection();

        pst = con.prepareStatement("SELECT COUNT(*) FROM donor");
        rs = pst.executeQuery();
        if (rs.next()) totalDonors = rs.getInt(1);
        rs.close(); pst.close();

        pst = con.prepareStatement("SELECT status, COUNT(*) FROM donor GROUP BY status");
        rs = pst.executeQuery();
        while (rs.next()) {
            String st = rs.getString(1);
            int c = rs.getInt(2);
            if ("A".equalsIgnoreCase(st)) approved = c;
            else if ("P".equalsIgnoreCase(st)) pending = c;
            else if ("D".equalsIgnoreCase(st)) rejected = c;
        }
        rs.close(); pst.close();

        String sqlEligible =
            "SELECT d.id, MAX(h.donation_date) AS last_dt " +
            "FROM donor d LEFT JOIN donorhistory h ON d.id=h.donor_id " +
            "GROUP BY d.id " +
            "HAVING last_dt IS NULL OR last_dt <= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)";
        pst = con.prepareStatement(sqlEligible);
        rs = pst.executeQuery();
        while (rs.next()) eligibleCount++;
        rs.close(); pst.close();

        pst = con.prepareStatement(
            "SELECT MONTH(donation_date) m, COUNT(*) c " +
            "FROM donorhistory " +
            "WHERE YEAR(donation_date)=? " +
            "GROUP BY MONTH(donation_date)"
        );
        pst.setInt(1, thisYear);
        rs = pst.executeQuery();
        while (rs.next()) {
            int m = rs.getInt("m");  // 1..12
            monthly[m - 1] = rs.getInt("c");
        }
        rs.close(); pst.close();

        pst = con.prepareStatement(
            "SELECT DAY(donation_date) d, COUNT(*) c " +
            "FROM donorhistory " +
            "WHERE YEAR(donation_date)=? AND MONTH(donation_date)=? " +
            "GROUP BY DAY(donation_date)"
        );
        pst.setInt(1, thisYear);
        pst.setInt(2, thisMonth);
        rs = pst.executeQuery();
        while (rs.next()) {
            int d = rs.getInt("d"); // 1..days
            daily[d - 1] = rs.getInt("c");
        }
        rs.close(); pst.close();

    } catch (Exception e) {
        out.println("<p style='color:#d00;text-align:center;margin-top:14px;'>Error: " + e.getMessage() + "</p>");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ig) {}
        try { if (pst != null) pst.close(); } catch (Exception ig) {}
        try { if (con != null) con.close(); } catch (Exception ig) {}
    }

    // Build JS arrays
    StringBuilder daysLabels = new StringBuilder();
    for (int i = 1; i <= daysInMonth; i++) {
        if (i > 1) daysLabels.append(",");
        daysLabels.append(i);
    }
    StringBuilder dailyData = new StringBuilder();
    for (int i = 0; i < daysInMonth; i++) {
        if (i > 0) dailyData.append(",");
        dailyData.append(daily[i]);
    }
    String monthsLabels = "'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'";
    StringBuilder monthlyData = new StringBuilder();
    for (int i = 0; i < 12; i++) {
        if (i > 0) monthlyData.append(",");
        monthlyData.append(monthly[i]);
    }

    String monthName = new DateFormatSymbols().getMonths()[thisMonth - 1];
%>

<%
    // ---- Blood-group counts (for cards) ----
    String[] BG_ORDER = {"A+","A-","B+","B-","AB+","AB-","O+","O-"};
    java.util.Map bgCount = new java.util.LinkedHashMap(); // raw types for max compatibility

    for (int i = 0; i < BG_ORDER.length; i++) {
        bgCount.put(BG_ORDER[i], new Integer(0));
    }

    Connection conBG = null; PreparedStatement pstBG = null; ResultSet rsBG = null;
    try {
        conBG = new dbconfig().getConnection();
        pstBG = conBG.prepareStatement("SELECT bg, COUNT(*) c FROM donor WHERE bg IS NOT NULL GROUP BY bg");
        rsBG = pstBG.executeQuery();
        while (rsBG.next()) {
            String g = rsBG.getString("bg");
            if (g != null && bgCount.containsKey(g)) bgCount.put(g, new Integer(rsBG.getInt("c")));
        }
    } catch (Exception e) {
        out.println("<p style='color:#d00;text-align:center;margin-top:8px;'>BG Count Error: "+e.getMessage()+"</p>");
    } finally {
        try { if (rsBG!=null) rsBG.close(); } catch(Exception ig){}
        try { if (pstBG!=null) pstBG.close(); } catch(Exception ig){}
        try { if (conBG!=null) conBG.close(); } catch(Exception ig){}
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <jsp:include page="adminheader.jsp" flush="true"/>

    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

    <style>
        body { background:#f5f7fb; margin:0; font-family: "Inter", Arial, sans-serif; }
        .page-wrap { width:95%; max-width:1200px; margin:20px auto 40px; }
        .breadcrumb-box { background:#eef1f7; border-radius:8px; padding:14px 18px; color:#6b7280; margin-bottom:18px; }
        .cards { display:grid; grid-template-columns: repeat(auto-fit,minmax(230px,1fr)); gap:16px; }
        .card-cta { border-radius:10px; color:#fff; padding:16px; box-shadow:0 4px 12px rgba(0,0,0,.08); }
        .card-cta h3{ margin:0 0 6px; font-size:20px; font-weight:700; }
        .card-cta p{ margin:2px 0 12px; opacity:.95; }
        .card-cta a{ display:inline-block; padding:8px 12px; border-radius:6px; background:rgba(255,255,255,.18); color:#fff; text-decoration:none; font-weight:600; }
        .c-a-p{background:#0d6efd;} .c-a-m{background:#0b5ed7;}
        .c-b-p{background:#198754;} .c-b-m{background:#157347;}
        .c-ab-p{background:#fd7e14;} .c-ab-m{background:#e96b06;}
        .c-o-p{background:#dc3545;} .c-o-m{background:#b02a37;}
        .charts { display:grid; grid-template-columns: 1fr; gap:18px; margin-top:18px; }
        @media (min-width: 992px){ .charts{ grid-template-columns:1fr 1fr; } }
        .chart-card{ background:#fff; border-radius:10px; box-shadow:0 4px 12px rgba(0,0,0,.06); padding:16px; }
        .chart-title{ margin:0 0 8px; color:#374151; font-weight:600; display:flex; align-items:center; gap:8px; }
        .chart-title i{ color:#6b7280; }
    </style>
</head>
<body>
<div class="page-wrap">
    <!-- Blood-group cards -->
    <div class="cards">
        <%
            for (java.util.Iterator it = bgCount.entrySet().iterator(); it.hasNext(); ) {
                java.util.Map.Entry e2 = (java.util.Map.Entry) it.next();
                String g = (String) e2.getKey();
                int c = ((Integer) e2.getValue()).intValue();

                String cls =
                    "A+".equals(g) ? "c-a-p"  :
                    "A-".equals(g) ? "c-a-m"  :
                    "B+".equals(g) ? "c-b-p"  :
                    "B-".equals(g) ? "c-b-m"  :
                    "AB+".equals(g)? "c-ab-p" :
                    "AB-".equals(g)? "c-ab-m" :
                    "O+".equals(g) ? "c-o-p"  : "c-o-m";
        %>
        <div class="card-cta <%= cls %>">
            <h3><%= g %></h3>
            <p>Donors: <b><%= c %></b></p>
            <a href="admin_bg_list.jsp?bg=<%= java.net.URLEncoder.encode(g, "UTF-8") %>">View Details</a>
        </div>
        <% } %>
    </div>

    <!-- Charts -->
    <div class="charts">
        <div class="chart-card">
            <h5 class="chart-title"><i class="fas fa-chart-area"></i> Donations – <%= monthName %> <%= thisYear %> (Daily)</h5>
            <canvas id="dailyChart" height="120"></canvas>
        </div>
        <div class="chart-card">
            <h5 class="chart-title"><i class="fas fa-chart-bar"></i> Donations by Month – <%= thisYear %></h5>
            <canvas id="monthlyChart" height="120"></canvas>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" flush="true"/>

<script>
    // Daily line area chart
    var dailyCtx = document.getElementById('dailyChart').getContext('2d');
    new Chart(dailyCtx, {
        type: 'line',
        data: {
            labels: [<%= daysLabels.toString() %>],
            datasets: [{
                label: 'Donations',
                data: [<%= dailyData.toString() %>],
                fill: true,
                borderWidth: 2,
                pointRadius: 3
            }]
        },
        options: {
            responsive: true,
            scales: {
                y: { beginAtZero: true, ticks: { stepSize: 1 } }
            }
        }
    });

    // Monthly bar chart
    var monthlyCtx = document.getElementById('monthlyChart').getContext('2d');
    new Chart(monthlyCtx, {
        type: 'bar',
        data: {
            labels: [<%= monthsLabels %>],
            datasets: [{
                label: 'Donations',
                data: [<%= monthlyData.toString() %>],
                borderWidth: 1
            }]
        },
        options: {
            responsive: true,
            scales: {
                y: { beginAtZero: true, ticks: { stepSize: 5 } }
            }
        }
    });
</script>
</body>
</html>
