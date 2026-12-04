<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, db.dbconfig"%>
<%@page import="java.time.*"%>
<%@page import="java.time.format.DateTimeFormatter"%>

<%
    // ---- Auth check ----
    Integer donorId = (Integer) session.getAttribute("donor_id");
    if (donorId == null || donorId == 0) {
%>
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8"><title>Access Required</title>
    <style>
      body{height:100vh;margin:0;display:flex;align-items:center;justify-content:center;background:#f5f5f5;font-family:Arial}
      .card{background:#fff;border:1px solid #ddd;border-radius:10px;padding:26px 32px;box-shadow:0 3px 10px rgba(0,0,0,.08);text-align:center;}
      .btn{display:inline-block;background:#dc3545;color:#fff;text-decoration:none;padding:9px 16px;border-radius:6px;font-weight:bold}
    </style>
  </head>
  <body>
    <div class="card">
      <h3>You are not logged in.</h3>
      <a href="regdonar.jsp" class="btn">Register / Login</a>
    </div>
  </body>
</html>
<%  return; } %>

<%
    // ---- Load donor ----
    Connection con = null;
    PreparedStatement pst = null;
    ResultSet rs = null;

    String name="", bg="", phno="", area="", city="", state="", pincode="", health="N";
    int weight=0;
    java.sql.Date dobSql = null;

    try {
        con = new dbconfig().getConnection();
        pst = con.prepareStatement("SELECT name, birth_date, weight, bg, phno, area, city, state, pincode, COALESCE(health_screened,'N') AS hs FROM donor WHERE id=?");
        pst.setInt(1, donorId);
        rs = pst.executeQuery();
        if (rs.next()) {
            name   = rs.getString("name");
            dobSql = rs.getDate("birth_date");
            weight = rs.getInt("weight");
            bg     = rs.getString("bg");
            phno   = rs.getString("phno");
            area   = rs.getString("area");
            city   = rs.getString("city");
            state  = rs.getString("state");
            pincode= rs.getString("pincode");
            health = rs.getString("hs");
        } else {
%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><title>Not Found</title></head>
<body><h3 style="text-align:center;margin-top:40px;">Donor not found.</h3></body></html>
<%
            try { if (rs!=null) rs.close(); } catch(Exception ig){}
            try { if (pst!=null) pst.close(); } catch(Exception ig){}
            try { if (con!=null) con.close(); } catch(Exception ig){}
            return;
        }
    } catch (Exception e) {
        out.println("<h3 style='text-align:center;margin-top:40px;color:#b00020;'>Error: "+e.getMessage()+"</h3>");
        try { if (rs!=null) rs.close(); } catch(Exception ig){}
        try { if (pst!=null) pst.close(); } catch(Exception ig){}
        try { if (con!=null) con.close(); } catch(Exception ig){}
        return;
    } finally {
        try { if (rs!=null) rs.close(); } catch(Exception ig){}
        try { if (pst!=null) pst.close(); } catch(Exception ig){}
        try { if (con!=null) con.close(); } catch(Exception ig){}
    }

    // ---- Prepare DOB strings and limits ----
    LocalDate today = LocalDate.now();
    LocalDate maxDob = today.minusYears(18); // must be >=18
    LocalDate minDob = today.minusYears(65); // and <=65

    String dobValue = (dobSql == null) ? "" : dobSql.toLocalDate().toString(); // yyyy-MM-dd
    String minDobStr = minDob.toString();
    String maxDobStr = maxDob.toString();

    // Precompute age (if we have DOB) to show a hint
    Integer ageYears = null;
    if (dobSql != null) {
        ageYears = Period.between(dobSql.toLocalDate(), today).getYears();
    }
%>

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Edit Profile</title>
  <%@include file="donorheader.jsp" %>
  <style>
    body{background:#f8f9fa;margin:0;font-family:Arial,sans-serif}
    .wrap{max-width:760px;margin:30px auto}
    .card{background:#fff;border:1px solid #ddd;border-radius:10px;box-shadow:0 2px 8px rgba(0,0,0,.06)}
    .card-h{background:#dc3545;color:#fff;padding:12px 16px;border-radius:10px 10px 0 0;font-weight:bold}
    .card-b{padding:16px}
    label{display:block;margin:10px 0 6px;font-weight:600;color:#333}
    input,select{width:100%;padding:9px 10px;border:1px solid #ccc;border-radius:6px;margin-bottom:10px}
    .row{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:12px}
    .btn-danger{width:100%;padding:10px;border:none;border-radius:6px;background:#dc3545;color:#fff;font-weight:700;cursor:pointer}
    .btn-danger:hover{background:#b30000}
    .note{color:#777;font-size:.92em}
    .muted{color:#666;font-size:.92em}
  </style>
</head>
<body>
<div class="wrap">
  <div class="card">
    <div class="card-h">Edit Profile</div>
    <div class="card-b">
      <form action="updateDonorProfile" method="post" onsubmit="return validateDob();">
        <div class="row">
          <div>
            <label>Full Name</label>
            <input type="text" name="name" value="<%= name %>" required>
          </div>

          <!-- DOB instead of Age -->
          <div>
            <label>Birth Date</label>
            <input type="date"
                   name="birth_date"
                   id="birth_date"
                   value="<%= dobValue %>"
                   min="<%= minDobStr %>"
                   max="<%= maxDobStr %>"
                   required>
          </div>

          <div>
            <label>Weight (kg)</label>
            <input type="number" name="weight" value="<%= weight %>" min="40" required>
          </div>

          <div>
            <label>Blood Group</label>
            <select name="bg" required>
              <option value="">Select</option>
              <option <%= "A+".equals(bg)?"selected":"" %>>A+</option>
              <option <%= "A-".equals(bg)?"selected":"" %>>A-</option>
              <option <%= "B+".equals(bg)?"selected":"" %>>B+</option>
              <option <%= "B-".equals(bg)?"selected":"" %>>B-</option>
              <option <%= "AB+".equals(bg)?"selected":"" %>>AB+</option>
              <option <%= "AB-".equals(bg)?"selected":"" %>>AB-</option>
              <option <%= "O+".equals(bg)?"selected":"" %>>O+</option>
              <option <%= "O-".equals(bg)?"selected":"" %>>O-</option>
            </select>
          </div>

          <div>
            <label>Phone</label>
            <input type="text" name="phno" value="<%= phno %>" maxlength="10" pattern="\\d{10}" required>
          </div>

          <div>
            <label>Health Screened (last 6–12 months)</label>
            <select name="health_screened" required>
              <option value="Y" <%= "Y".equalsIgnoreCase(health)?"selected":"" %>>Yes</option>
              <option value="N" <%= !"Y".equalsIgnoreCase(health)?"selected":"" %>>No</option>
            </select>
          </div>

          <div>
            <label>Area</label>
            <input type="text" name="area" value="<%= area %>" required>
          </div>
          <div>
            <label>City</label>
            <input type="text" name="city" value="<%= city %>" required>
          </div>
          <div>
            <label>State</label>
            <input type="text" name="state" value="<%= state %>" required>
          </div>
          <div>
            <label>Pincode</label>
            <input type="text" name="pincode" value="<%= pincode %>" pattern="\\d{6}" required>
          </div>
        </div>

        <hr style="margin:14px 0;">
        <label>Change Password (optional)</label>
        <input type="password" name="new_pw" placeholder="New password (leave blank to keep same)">
        <input type="password" name="confirm_pw" placeholder="Confirm new password">
        <div class="note">Leave both password fields empty if you don’t want to change it. Minimum length 6.</div>

        <button type="submit" class="btn-danger" style="margin-top:12px;">Save Changes</button>
      </form>
    </div>
  </div>
</div>

<script>
  // Client-side DOB validation (keeps 18–65 window even if user manipulates DOM)
  function validateDob() {
    const dobEl = document.getElementById('birth_date');
    if (!dobEl || !dobEl.value) return true;

    const dob = new Date(dobEl.value + 'T00:00:00');
    const today = new Date();
    const min = new Date();
    min.setFullYear(today.getFullYear() - 65);
    const max = new Date();
    max.setFullYear(today.getFullYear() - 18);

    if (dob < min || dob > max) {
      alert('DOB must make the donor age between 18 and 65 years.');
      return false;
    }
    return true;
  }
</script>

<%@include file="footer.jsp" %>
</body>
</html>
