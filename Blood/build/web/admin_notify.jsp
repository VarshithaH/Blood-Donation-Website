<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Send Notification</title>
        <%@include file="adminheader.jsp" %>
        <style>
            body {
                font-family: Arial, sans-serif;
                background: #f8f9fa;
                margin: 0;
                padding: 0;
            }
            .notify-wrap {
                max-width: 520px;
                margin: 80px auto;
                background: #fff;
                padding: 28px 30px;
                border-radius: 10px;
                box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            }
            h2 {
                text-align: center;
                color: #c9302c;
                margin: 0 0 18px;
                font-family: cursive;
            }
            label {
                display: block;
                margin: 10px 0 6px;
                font-weight: 600;
                color: #333;
            }
            input[type="text"] {
                width: 100%;
                padding: 9px 10px;
                border: 1px solid #ccc;
                border-radius: 6px;
            }
            .btn-danger {
                width: 100%;
                padding: 10px;
                border: none;
                border-radius: 6px;
                background: #dc3545;
                color: #fff;
                font-weight: 700;
                cursor: pointer;
                margin-top: 14px;

            }
            .btn-danger:hover { background: #b52a35; }
            .hint { color: #777; font-size: 0.9em; margin-top: 6px; }
        </style>
    </head>
    <body>

        <%
            // ✅ alert on redirect (feedback)
            String msg = request.getParameter("msg");
            if (msg != null) {
        %>
        <script>
            <% if ("sent".equalsIgnoreCase(msg)) { %>
    alert("Notification sent successfully!");
            <% } else if ("error".equalsIgnoreCase(msg)) { %>
    alert("Error sending notification. Please try again.");
            <% } %>
        </script>
        <%
            }
        %>

        <div class="notify-wrap">
            <h2>Send Notification</h2>
            <!-- ✅ fixed servlet name: sendnotification (small n) -->
            <form action="sendnotification" method="post">
                <label>Donor ID</label>
                <input type="text" name="donor_id" required>

                <label>Message</label>
                <input type="text" name="msg" required>
                <div class="hint">Example: “Please visit hospital on Friday 10 AM.”</div>

                <button type="submit" class="btn-danger">Send</button>
            </form>
        </div>
        <br>
        <br>
        <br>
        <%@include file="footer.jsp" %>
    </body>
</html>
