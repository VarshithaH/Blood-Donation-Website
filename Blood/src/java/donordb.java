import db.dbconfig;
import java.io.IOException;
import java.security.MessageDigest;
import java.sql.*;
import java.time.LocalDate;
import java.time.Period;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/donordb")
public class donordb extends HttpServlet {

    private static String sha256Hex(String s) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] dig = md.digest(s.getBytes("UTF-8"));
        StringBuilder sb = new StringBuilder(dig.length * 2);
        for (byte b : dig) sb.append(String.format("%02x", b));
        return sb.toString();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name  = request.getParameter("name");
        String dobStr = request.getParameter("dob");        // <-- NEW
        int weight  = Integer.parseInt(request.getParameter("weight"));
        String bg   = request.getParameter("bg");
        String phno = request.getParameter("phno");

        String health = request.getParameter("health_screened");
        if (!"Y".equals(health) && !"N".equals(health)) health = "N";

        String pw  = request.getParameter("pw");
        String cpw = request.getParameter("cpw");

        String area    = request.getParameter("area");
        String city    = request.getParameter("city");
        String state   = request.getParameter("state");
        String pincode = request.getParameter("pincode");

        // Basic checks
        if (pw == null || cpw == null || !pw.equals(cpw) || pw.length() < 6) {
            response.sendRedirect("regdonar.jsp?msg=Password%20invalid%20or%20mismatch");
            return;
        }
        if (dobStr == null || dobStr.isEmpty()) {
            response.sendRedirect("regdonar.jsp?msg=Date%20of%20Birth%20required");
            return;
        }

        LocalDate dob;
        try {
            dob = LocalDate.parse(dobStr); // yyyy-MM-dd
        } catch (Exception e) {
            response.sendRedirect("regdonar.jsp?msg=Invalid%20Date%20of%20Birth");
            return;
        }

        int age = Period.between(dob, LocalDate.now()).getYears();
        if (age < 18 || age > 65) {
            response.sendRedirect("regdonar.jsp?msg=Not%20eligible%20(age%20must%20be%2018-65)");
            return;
        }
        if (weight < 50) {
            response.sendRedirect("regdonar.jsp?msg=Not%20eligible%20(weight%20<50kg)");
            return;
        }

        try (Connection con = new dbconfig().getConnection()) {
            String sql =
                "INSERT INTO donor " +
                "(name, birth_date, weight, bg, phno, password_hash, health_screened, area, city, state, pincode, status) " +
                "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)";

            try (PreparedStatement pst = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                pst.setString(1, name);
                pst.setDate(2, Date.valueOf(dob));       // <-- store DOB
                pst.setInt(3, weight);
                pst.setString(4, bg);
                pst.setString(5, phno);
                pst.setString(6, sha256Hex(pw));
                pst.setString(7, health);
                pst.setString(8, area);
                pst.setString(9, city);
                pst.setString(10, state);
                pst.setString(11, pincode);
                pst.setString(12, "P");
                pst.executeUpdate();

                try (ResultSet rs = pst.getGeneratedKeys()) {
                    if (rs.next()) request.getSession().setAttribute("donor_id", rs.getInt(1));
                }
            }

            response.sendRedirect("donordashboard.jsp?msg=success");
        } catch (SQLIntegrityConstraintViolationException dup) {
            response.sendRedirect("regdonar.jsp?msg=Phone%20already%20registered");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("regdonar.jsp?msg=error");
        }
    }
}
