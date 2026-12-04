<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<%@page import="java.text.SimpleDateFormat, java.util.Date"%>

<%
    // ---- Auth check ----
    Integer donorId = (Integer) session.getAttribute("donor_id");
    if (donorId == null || donorId.intValue() == 0) {
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8"><title>Access Required</title>
        <style>
            html, body { height:100%; margin:0; }
            body { font-family: Arial, sans-serif; background:#f5f5f5; display:flex; align-items:center; justify-content:center; }
            .card{ background:#fff; border:1px solid #ddd; border-radius:10px; padding:26px 32px; box-shadow:0 3px 10px rgba(0,0,0,.08); text-align:center;}
            .btn{ display:inline-block; background:#dc3545; color:#fff; text-decoration:none; padding:9px 16px; border-radius:6px; font-weight:bold;}
            .btn:hover{ background:#b30000;}
        </style>
    </head>
    <body>
        <div class="card">
            <h3>You are not logged in.</h3>
            <a href="regdonar.jsp" class="btn">Register / Login</a>
        </div>
    </body>
</html>
<%
        return;
    }
%>

<%
    // ---- Load donor BG for read-only field ----
    String donorBG = "";
    Connection conBG = null;
    PreparedStatement pstBG = null;
    ResultSet rsBG = null;

    try {
        conBG = new dbconfig().getConnection();
        pstBG = conBG.prepareStatement("SELECT bg FROM donor WHERE id=?");
        pstBG.setInt(1, donorId.intValue());
        rsBG = pstBG.executeQuery();
        if (rsBG.next()) {
            donorBG = rsBG.getString("bg");
        }
    } catch (Exception e) {
        // ignore; show empty field if fails
    } finally {
        try {
            if (rsBG != null) {
                rsBG.close();
            }
        } catch (Exception ig) {
        }
        try {
            if (pstBG != null) {
                pstBG.close();
            }
        } catch (Exception ig) {
        }
        try {
            if (conBG != null) {
                conBG.close();
            }
        } catch (Exception ig) {
        }
    }

    // Today's date for default + max
    String todayStr = new SimpleDateFormat("yyyy-MM-dd").format(new Date());

    // Popup alerts after redirect (from addHistory servlet)
    String msg = request.getParameter("msg");
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Add Donation History</title>
        <%@include file="donorheader.jsp" %>

        <style>
            body{ background:#f8f9fa; margin:0; font-family: Arial, sans-serif;}
            .wrap{ max-width: 720px; margin: 40px auto; }
            h2{ text-align:center; color:#c9302c; margin-bottom:18px; font-family:cursive; }
            .card{ background:#fff; border:1px solid #ddd; border-radius:10px; box-shadow:0 2px 8px rgba(0,0,0,.06); margin-bottom:18px; }
            .card-h{ background:#dc3545; color:#fff; padding:10px 16px; border-radius:10px 10px 0 0; font-weight:bold; }
            .card-b{ padding:16px 18px; }
            label{ display:block; margin:10px 0 6px; font-weight:600; color:#333; }
            input[type="text"], input[type="date"], textarea{
                width:100%; padding:9px 10px; border:1px solid #ccc; border-radius:6px; font-size:15px; margin-bottom:12px;
            }
            input[readonly] { background:#f3f3f3; }
            textarea{ resize:none; height:80px; }
            .btn-danger{ width:100%; padding:10px; border:none; border-radius:6px; background:#dc3545; color:#fff; font-weight:700; cursor:pointer; }
            .btn-danger:hover{ background:#b30000; }
            .note{ color:#777; font-size:.92em; }
        </style>
    </head>
    <body>

        <% if (msg != null) { %>
        <script>
            <% if ("added".equalsIgnoreCase(msg)) { %>
            alert("Donation history added successfully!");
            <% } else if ("error".equalsIgnoreCase(msg)) { %>
            alert("Error while adding history. Please try again.");
            <% } %>
        </script>
        <% }%>

        <div class="wrap">
            <h2>Add Donation History</h2>

            <!-- ONLY the Add form (NO summary on this page) -->
            <div class="card">
                <div class="card-h">Fill This Form</div>
                <div class="card-b">
                    <form action="addHistory" method="post">
                        <label>Blood Group</label>
                        <input type="text" name="bg" value="<%= (donorBG == null ? "" : donorBG)%>" readonly>

                        <label>Donation Date</label>
                        <input type="date" name="donation_date" value="<%= todayStr%>" max="<%= todayStr%>" required>
                        
                        <label>Donated To (Person / Patient name)</label>
                        <input type="text" name="recipient_name" placeholder="e.g., Rakesh Kumar">

                        <label>Purpose</label>
                        <input type="text" name="purpose" placeholder="e.g., Surgery / Accident / Thalassemia">

                        <label>Hospital Name</label>
                        <input type="text" name="hospital" placeholder="Enter Hospital Name" required>

                        <label>Remarks</label>
                        <textarea name="remarks" placeholder="Any remarks (optional)"></textarea>

                        <button type="submit" class="btn-danger">Add History</button>
                    </form>
                    <p class="note" style="margin-top:8px;">Leave the date as today if you donated today.</p>
                </div>
            </div>
        </div>

        <%@include file="footer.jsp" %>
    </body>
</html>
