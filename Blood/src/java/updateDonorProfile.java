
import db.dbconfig;
import java.io.IOException;
import java.io.PrintWriter;
import java.security.MessageDigest;
import java.sql.*;
import java.time.LocalDate;
import java.time.Period;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/updateDonorProfile")
public class updateDonorProfile extends HttpServlet {

    private static String sha256Hex(String s) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] dig = md.digest(s.getBytes("UTF-8"));
        StringBuilder sb = new StringBuilder(dig.length * 2);
        for (byte b : dig) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        resp.setContentType("text/html; charset=UTF-8");
        PrintWriter out = resp.getWriter();

        // ---- auth ----
        HttpSession session = req.getSession(false);
        Integer donorId = (session == null) ? null : (Integer) session.getAttribute("donor_id");
        if (donorId == null || donorId == 0) {
            out.println("<script>alert('Not logged in');window.location.href='regdonar.jsp';</script>");
            return;
        }

        // ---- params ----
        String name = req.getParameter("name");
        String dobStr = req.getParameter("birth_date"); // yyyy-MM-dd (from <input type="date">)
        String weightStr = req.getParameter("weight");
        String bg = req.getParameter("bg");
        String phno = req.getParameter("phno");
        String health = req.getParameter("health_screened");
        String area = req.getParameter("area");
        String city = req.getParameter("city");
        String state = req.getParameter("state");
        String pincode = req.getParameter("pincode");

        String newPw = req.getParameter("new_pw");
        String confirmPw = req.getParameter("confirm_pw");

        // ---- basic validation ----
        int weight = 0;
        try {
            weight = Integer.parseInt(weightStr);
        } catch (Exception ignore) {
        }

        if (name == null || name.trim().isEmpty()
                || dobStr == null || dobStr.trim().isEmpty()
                || bg == null || bg.trim().isEmpty()) {
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }

        // phone/pincode format
        if (phno == null || !phno.matches("\\d{10}")) {
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }
        if (pincode == null || !pincode.matches("\\d{6}")) {
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }

        if (health == null || (!health.equals("Y") && !health.equals("N"))) {
            health = "N";
        }

        if (weight < 40) { // keep >=40 here; change to 50 if you want to enforce the same as registration
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }

        // DOB parse + age window 18–65
        LocalDate dob;
        try {
            dob = LocalDate.parse(dobStr); // expects yyyy-MM-dd
        } catch (Exception e) {
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }
        LocalDate today = LocalDate.now();
        int ageYears = Period.between(dob, today).getYears();
        if (ageYears < 18 || ageYears > 65) {
            resp.sendRedirect("donordashboard.jsp?msg=error");
            return;
        }

        boolean changePw = (newPw != null && !newPw.trim().isEmpty())
                || (confirmPw != null && !confirmPw.trim().isEmpty());
        if (changePw) {
            if (newPw == null || confirmPw == null || !newPw.equals(confirmPw) || newPw.length() < 6) {
                resp.sendRedirect("donordashboard.jsp?msg=bad-pass");
                return;
            }
        }

        // ---- DB ops ----
        try (Connection con = new dbconfig().getConnection()) {
            // unique phone (friendlier error than raw constraint)
            try (PreparedStatement chk = con.prepareStatement(
                    "SELECT id FROM donor WHERE phno=? AND id<>? LIMIT 1")) {
                chk.setString(1, phno);
                chk.setInt(2, donorId);
                try (ResultSet r = chk.executeQuery()) {
                    if (r.next()) {
                        resp.sendRedirect("donordashboard.jsp?msg=dup-phone");
                        return;
                    }
                }
            }

            // Build UPDATE (note: no 'age' column; we set birth_date)
            String sql = "UPDATE donor SET name=?, birth_date=?, weight=?, bg=?, phno=?, "
                    + "health_screened=?, area=?, city=?, state=?, pincode=?"
                    + (changePw ? ", password_hash=?" : "")
                    + " WHERE id=?";

            try (PreparedStatement pst = con.prepareStatement(sql)) {
                int i = 1;
                pst.setString(i++, name.trim());
                pst.setDate(i++, java.sql.Date.valueOf(dob));
                pst.setInt(i++, weight);
                pst.setString(i++, bg);
                pst.setString(i++, phno);
                pst.setString(i++, health);
                pst.setString(i++, area);
                pst.setString(i++, city);
                pst.setString(i++, state);
                pst.setString(i++, pincode);
                if (changePw) {
                    pst.setString(i++, sha256Hex(newPw));
                }
                pst.setInt(i++, donorId);

                pst.executeUpdate();
            }

            resp.sendRedirect("donordashboard.jsp?msg=profile-updated");
        } catch (SQLIntegrityConstraintViolationException dup) {
            resp.sendRedirect("donordashboard.jsp?msg=dup-phone");
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("donordashboard.jsp?msg=error");
        }
    }
}
