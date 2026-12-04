<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Find Donors</title>
        <%@include file="header.jsp" %>

        <style>
            body { background:#f8f9fa; margin:0; font-family: Arial, sans-serif; }
            .wrap{ max-width: 1000px; margin: 30px auto; }
            .card{ background:#fff; border:1px solid #ddd; border-radius:10px; box-shadow:0 6px 20px rgba(0,0,0,.12); }
            .card-h{ background:#dc3545; color:#fff; padding:12px 16px; border-radius:10px 10px 0 0; font-weight:700; }
            .card-b{ padding:16px; }
            table{ width:100%; border-collapse: collapse; margin-top:12px; }
            th,td{ border:1px solid #eee; padding:8px; text-align:left; }
            th{ background:#dc3545; color:#fff; }
            .row { display:flex; gap:12px; flex-wrap:wrap; }
            .row > * { flex:1 1 240px; }
            .btn{ background:#dc3545; color:#fff; border:none; padding:10px 14px; border-radius:6px; cursor:pointer; }
            .btn:hover{ background:#b52a35; }
            .muted{ color:#777; }
            input, select { width:100%; padding:9px 10px; border:1px solid #ccc; border-radius:6px; }
            label{ display:block; margin-bottom:6px; font-weight:600; color:#333; }
            .help { font-size:.92em; color:#666; margin-top:4px; }
            .call a { text-decoration:none; }
            .pill { display:inline-block; padding:4px 8px; border-radius:10px; background:#f1f1f1; }
        </style>
    </head>
    <body>
        <div class="wrap">
            <div class="card">
                <div class="card-h">Search Approved Donors</div>
                <div class="card-b">
                    <form action="searchDonors" method="get" class="row">
                        <div>
                            <label>Blood Group</label>
                            <select name="bg" required>
                                <option value="">Select</option>
                                <option>A+</option><option>A-</option>
                                <option>B+</option><option>B-</option>
                                <option>AB+</option><option>AB-</option>
                                <option>O+</option><option>O-</option>
                            </select>
                        </div>

                        <div>
                            <label>Location</label>
                            <input type="text" name="q" placeholder="e.g. Bengaluru OR MG Road OR Karnataka OR 560001">
                            <div class="help">You can search with any of these three: <b>City</b>, <b>Area</b>, <b>State</b> (or even <b>Pincode</b>).</div>
                        </div>

                        <div style="align-self:end">
                            <button class="btn" type="submit">Search</button>
                        </div>
                    </form>

                    <%
                        String msg = request.getParameter("msg");
                        if (msg != null) {
                            String safe = msg.replace("\"", "\\\"");
                    %>
                    <script> alert("<%= safe%>");</script>
                    <%
                        }
                    %>

                    <%
                        java.util.List<java.util.Map<String, String>> donors
                                = (java.util.List<java.util.Map<String, String>>) request.getAttribute("donors");

                        if (donors != null) {
                            if (donors.isEmpty()) {
                    %>
                    <br>
                    <h4 style="color: red;">No donors found for your criteria.</h4>
                    <%
                    } else {
                    %>
                    <table>
                        <thead>
                            <tr>
                                <th>Sl.No</th>
                                <th>Name</th>
                                <th>Blood Group</th>
                                <th>Phone</th>
                                <th>Area</th>
                                <th>City</th>
                                <th>State</th>
                                <th>Pincode</th>
                                <th>Total Donations</th>   <!-- NEW -->
                                <th>Last Donated</th>      <!-- NEW -->
                                <th>Call</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                int sl = 0;
                                for (java.util.Map<String, String> d : donors) {
                                    String ph = d.get("phno");
                            %>
                            <tr>
                                <td><%= (++sl)%></td>
                                <td><%= d.get("name")%></td>
                                <td><span class="pill"><%= d.get("bg")%></span></td>
                                <td><%= ph%></td>
                                <td><%= d.get("area")%></td>
                                <td><%= d.get("city")%></td>
                                <td><%= d.get("state")%></td>
                                <td><%= d.get("pincode")%></td>
                                <td><%= d.get("donation_count")%></td>   <!-- NEW -->
                                <td><%= d.get("last_donation")%></td>    <!-- NEW -->
                                <td class="call">
                                    <% if (ph != null && ph.trim().length() > 0) {%>
                                    <a class="btn" href="tel:<%= ph%>">Call</a>
                                    <% } else { %>
                                    <span class="muted">N/A</span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>

                    <%
                            }
                        }
                    %>
                </div>
            </div>
        </div>

        <br><br><br><br>
        <%@include file="footer.jsp" %>
    </body>
</html>
