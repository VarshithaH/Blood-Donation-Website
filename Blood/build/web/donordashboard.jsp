<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<%@page import="java.util.Calendar, java.util.Date"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.time.*" %>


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
            .center-card { background: #fff; border: 1px solid #ddd; border-radius: 10px; padding: 28px 36px; text-align: center; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
            .center-card h3 { margin: 0 0 14px; color: #333; }
            .btn { display: inline-block; background: #dc3545; color: #fff; padding: 9px 16px; border-radius: 6px; text-decoration: none; font-weight: bold; }
            .btn:hover { background: #c82333; }
        </style>
    </head>
    <body>
        <div class="center-card">
            <h3>You are not logged in</h3>
            <a href="regdonar.jsp" class="btn">Register / Login</a>
        </div>
    </body>
</html>
<%
        return;
    }
%>

<%
    // ---- JDBC handles ----
    Connection con = null;
    PreparedStatement pstDonor = null, pstCountTotal = null, pstCount3m = null, pstLastDate = null;
    ResultSet rsDonor = null, rsCountTotal = null, rsCount3m = null, rsLastDate = null;

    // Donor profile locals
    String dName = null, dBG = null, dPh = null, dStatus = null;
    String dArea = null, dCity = null, dState = null, dPin = null;
    int dAge = 0, dWeight = 0;

    // Donation stats
    int totalDonations = 0;
    int donationsIn3m = 0;
    java.sql.Date lastDonationSql = null;
    String nextEligibleText = "Eligible now";
    String gapLeftText = "0 month(s)";

    try {
        con = new dbconfig().getConnection();

        // ---- Load donor ----
        pstDonor = con.prepareStatement("SELECT * FROM donor WHERE id=?");
        pstDonor.setInt(1, donorId.intValue());
        rsDonor = pstDonor.executeQuery();

        if (!rsDonor.next()) {
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Donor Not Found</title>
        <style>
            html, body { height: 100%; margin: 0; }
            body { font-family: Arial, sans-serif; background: #f5f5f5; display: flex; align-items: center; justify-content: center; }
            .center-card { background: #fff; border: 1px solid #ddd; border-radius: 10px; padding: 28px 36px; text-align: center; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
            .center-card h3 { margin: 0 0 14px; color: #333; }
            .btn { display: inline-block; background: #dc3545; color: #fff; padding: 9px 16px; border-radius: 6px; text-decoration: none; font-weight: bold; }
            .btn:hover { background: #c82333; }
        </style>
    </head>
    <body>
        <div class="center-card">
            <h3>Donor not found</h3>
            <a href="regdonar.jsp" class="btn">Register</a>
        </div>
    </body>
</html>
<%
        try {
            rsDonor.close();
        } catch (Exception ig) {
        }
        try {
            pstDonor.close();
        } catch (Exception ig) {
        }
        try {
            con.close();
        } catch (Exception ig) {
        }
        return;
    }

    dStatus = rsDonor.getString("status");
    if (!"A".equalsIgnoreCase(dStatus)) {
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Pending Approval</title>
        <style>
            html, body { height: 100%; margin: 0; }
            body { font-family: Arial, sans-serif; background: #f5f5f5; display: flex; align-items: center; justify-content: center; }
            .center-card { background: #fff; border: 1px solid #ddd; border-radius: 10px; padding: 28px 36px; text-align: center; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
            .center-card h3 { margin: 0 0 10px; color: #333; }
            .muted { color: #777; margin-bottom: 14px; }
            .btn { display: inline-block; background: #dc3545; color: #fff; padding: 9px 16px; border-radius: 6px; text-decoration: none; font-weight: bold; }
            .btn:hover { background: #c82333; }
        </style>
    </head>
    <body>
        <div class="center-card">
            <h3>Your account is pending admin approval</h3>
            <div class="muted">You’ll be able to access the dashboard after approval.</div>
            <a href="index.jsp" class="btn">Go to Home</a>
        </div>
    </body>
</html>
<%
            try {
                rsDonor.close();
            } catch (Exception ig) {
            }
            try {
                pstDonor.close();
            } catch (Exception ig) {
            }
            try {
                con.close();
            } catch (Exception ig) {
            }
            return;
        }

        // Copy fields to locals (DOB -> computed age)
        dName = rsDonor.getString("name");
        dWeight = rsDonor.getInt("weight");
        dBG = rsDonor.getString("bg");
        dPh = rsDonor.getString("phno");
        dArea = rsDonor.getString("area");
        dCity = rsDonor.getString("city");
        dState = rsDonor.getString("state");
        dPin = rsDonor.getString("pincode");

// NEW: get birth_date and compute age
        java.sql.Date dobSql = rsDonor.getDate("birth_date");
        if (dobSql != null) {
            java.time.LocalDate dobLd = dobSql.toLocalDate();
            dAge = java.time.Period.between(dobLd, java.time.LocalDate.now()).getYears();
        } else {
            dAge = 0; // fallback if no DOB
        }

        try {
            rsDonor.close();
        } catch (Exception ig) {
        }
        try {
            pstDonor.close();
        } catch (Exception ig) {
        }

        // ---- Stats ----
        // Total donations
        pstCountTotal = con.prepareStatement(
                "SELECT COUNT(*) FROM donorhistory WHERE donor_id=?"
        );
        pstCountTotal.setInt(1, donorId);
        rsCountTotal = pstCountTotal.executeQuery();
        if (rsCountTotal.next()) {
            totalDonations = rsCountTotal.getInt(1);
        }

        // Donations in last 3 months
        pstCount3m = con.prepareStatement(
                "SELECT COUNT(*) FROM donorhistory WHERE donor_id=? AND donation_date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)"
        );
        pstCount3m.setInt(1, donorId);
        rsCount3m = pstCount3m.executeQuery();
        if (rsCount3m.next()) {
            donationsIn3m = rsCount3m.getInt(1);
        }

        // Last donation date
        pstLastDate = con.prepareStatement(
                "SELECT MAX(donation_date) AS last_dt FROM donorhistory WHERE donor_id=?"
        );
        pstLastDate.setInt(1, donorId);
        rsLastDate = pstLastDate.executeQuery();
        if (rsLastDate.next()) {
            lastDonationSql = rsLastDate.getDate("last_dt");
        }

        // Next eligible (3 months after last)
        if (lastDonationSql != null) {
            Calendar cal = Calendar.getInstance();
            cal.setTime(new Date(lastDonationSql.getTime()));
            cal.add(Calendar.MONTH, 3);
            Date nextEligible = cal.getTime();

            Date today = new Date();
            if (nextEligible.after(today)) {
                long msLeft = nextEligible.getTime() - today.getTime();
                long daysLeft = msLeft / (1000L * 60L * 60L * 24L);
                long monthsLeft = (long) Math.ceil(daysLeft / 30.0);
                nextEligibleText = String.format("%1$tY-%1$tm-%1$td", nextEligible);
                gapLeftText = monthsLeft + " month(s) (~" + daysLeft + " day(s)) left";
            } else {
                nextEligibleText = "Eligible now";
                gapLeftText = "0 month(s)";
            }
        }
    } catch (Exception e) {
        out.println("<h3 style='color:#b00020;text-align:center;margin-top:20px;'>Error: " + e.getMessage() + "</h3>");
    }
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Donor Dashboard</title>
        <%@include file="donorheader.jsp" %>
        <style>
            body { background: #f5f5f5; margin: 0; padding: 0; font-family: Arial, sans-serif; }
            .container { width: 85%; margin: 30px auto; }
            h2 { color: #c9302c; text-align: center; margin-bottom: 30px; }
            .card, .dashboard-card { background:#fff; border:1px solid #ddd; border-radius:8px; margin-bottom:22px; box-shadow:0 2px 8px rgba(0,0,0,.06); }
            .card-h, .dashboard-header { background:#dc3545; color:#fff; padding:10px 16px; border-radius:8px 8px 0 0; font-weight:bold; }
            .card-b, .p-3 { padding:14px 16px; }
            .text-muted { color:#777; font-size:0.9em; }
            .stats { display:grid; grid-template-columns: repeat(auto-fit, minmax(220px,1fr)); gap:12px; }
            .stat-box { background:#fff; border:1px solid #eee; border-radius:8px; padding:12px 14px; }
            .stat-box b { color:#c9302c; }
        </style>
    </head>
    <body>
        <%
            String msg = request.getParameter("msg");
            if ("profile-updated".equals(msg)) {
        %>
        <script>alert('Profile updated successfully!');</script>
        <%
        } else if ("dup-phone".equals(msg)) {
        %>
        <script>alert('This phone number is already registered.');</script>
        <%
        } else if ("bad-pass".equals(msg)) {
        %>
        <script>alert('Password mismatch or too short (min 6 characters).');</script>
        <%
        } else if ("error".equals(msg)) {
        %>
        <script>alert('Error updating profile. Please try again.');</script>
        <%
            }
        %>

        <div class="container">
            <h2>Welcome, <%= dName%></h2>

            <!-- Your Donation Summary (VISIBLE on Dashboard) -->
            <div class="card">
                <div class="card-h">Your Donation Summary</div>
                <div class="card-b">
                    <p><strong>Total Donations:</strong> <%= totalDonations%></p>
                    <p><strong>Your Blood Group:</strong> <%= (dBG == null ? "" : dBG)%></p>
                    <p class="text-muted">Tip: Each time you donate, add an entry so you can track your history.</p>
                </div>
            </div>

            <!-- Donation Eligibility & Stats -->
            <div class="dashboard-card">
                <div class="dashboard-header"><h4>Donation Eligibility</h4></div>
                <div class="p-3">
                    <div class="stats">
                        <%
                            SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");
                            String lastDonationFormatted = (lastDonationSql == null) ? "-" : sdf.format(lastDonationSql);
                            String nextEligibleFormatted = nextEligibleText;
                            try {
                                if (nextEligibleText != null && nextEligibleText.matches("\\d{4}-\\d{2}-\\d{2}")) {
                                    java.sql.Date nextDate = java.sql.Date.valueOf(nextEligibleText);
                                    nextEligibleFormatted = sdf.format(nextDate);
                                }
                            } catch (Exception ignore) {
                            }
                        %>
                        <div class="stat-box">
                            <div>Last Donation Date</div>
                            <div><b><%= lastDonationFormatted%></b></div>
                        </div>
                        <div class="stat-box">
                            <div>Next Eligible On</div>
                            <div><b><%= nextEligibleFormatted%></b></div>
                        </div>
                        <div class="stat-box">
                            <div>Time Left to Donate</div>
                            <div><b><%= gapLeftText%></b></div>
                        </div>
                    </div>
                    <p class="text-muted" style="margin-top:10px;">Note: A minimum gap of 2-3 months is considered between whole blood donations.</p>
                </div>
            </div>

            <!-- Profile Info -->
            <div class="dashboard-card">
                <div class="dashboard-header"><h4>Profile Information</h4></div>
                <div class="p-3">
                    <p><strong>Age:</strong> <%= dAge%></p>
                    <p><strong>Weight:</strong> <%= dWeight%> kg</p>
                    <p><strong>Blood Group:</strong> <%= dBG%></p>
                    <p><strong>Phone:</strong> <%= dPh%></p>
                    <p><strong>Area:</strong> <%= (dArea == null ? "" : dArea)%></p>
                    <p><strong>City:</strong> <%= (dCity == null ? "" : dCity)%></p>
                    <p><strong>State:</strong> <%= (dState == null ? "" : dState)%></p>
                    <p><strong>Pincode:</strong> <%= (dPin == null ? "" : dPin)%></p>

                    <!-- Edit Profile button -->
                    <a href="donor_profile_edit.jsp"
                       class="btn"
                       style="display:inline-block;margin-top:10px;background:#dc3545;color:#fff;padding:8px 12px;border-radius:6px;text-decoration:none;">
                        Edit Profile
                    </a>
                </div>
            </div>

        </div>
        <%@include file="footer.jsp" %>
    </body>
</html>

<%
    // ---- finally close resources ----
    try {
        if (rsLastDate != null) {
            rsLastDate.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (pstLastDate != null) {
            pstLastDate.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (rsCount3m != null) {
            rsCount3m.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (pstCount3m != null) {
            pstCount3m.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (rsCountTotal != null) {
            rsCountTotal.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (pstCountTotal != null) {
            pstCountTotal.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (rsDonor != null) {
            rsDonor.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (pstDonor != null) {
            pstDonor.close();
        }
    } catch (Exception ig) {
    }
    try {
        if (con != null) {
            con.close();
        }
    } catch (Exception ig) {
    }
%>
