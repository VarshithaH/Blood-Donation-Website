
import db.dbconfig;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/updatedonor")
public class updatedonor extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        String st = request.getParameter("st"); // "A" or "D"

        response.setContentType("text/html; charset=UTF-8");
        PrintWriter out = response.getWriter();

        try (Connection con = new dbconfig().getConnection()) {

            // Load donor for checks (use birth_date to compute age)
            String health = "N";
            Integer ageYears = null;
            int weight = 0;

            String q = "SELECT COALESCE(health_screened,'N') AS hs, "
                    + "       COALESCE(TIMESTAMPDIFF(YEAR, birth_date, CURDATE()), NULL) AS age_years, "
                    + "       weight "
                    + "FROM donor WHERE id=?";
            try (PreparedStatement p = con.prepareStatement(q)) {
                p.setInt(1, id);
                try (ResultSet r = p.executeQuery()) {
                    if (r.next()) {
                        health = r.getString("hs");
                        Object ageObj = r.getObject("age_years");
                        ageYears = (ageObj == null) ? null : r.getInt("age_years");
                        weight = r.getInt("weight");
                    } else {
                        out.println("<script>alert('Donor not found');window.location.href='admin_donors.jsp';</script>");
                        return;
                    }
                }
            }

            // If trying to approve, enforce rules
            if ("A".equalsIgnoreCase(st)) {
                if (!"Y".equalsIgnoreCase(health)) {
                    out.println("<script>alert('Cannot approve: Health screening = No');window.location.href='admin_donors.jsp';</script>");
                    return;
                }
                if (ageYears == null) {
                    out.println("<script>alert('Cannot approve: Birth date missing, cannot verify age.');window.location.href='admin_donors.jsp';</script>");
                    return;
                }
                if (ageYears < 18 || ageYears > 65) {
                    out.println("<script>alert('Cannot approve: Age must be between 18 and 65.');window.location.href='admin_donors.jsp';</script>");
                    return;
                }
                if (weight < 50) {
                    out.println("<script>alert('Cannot approve: Weight must be ≥ 50 kg.');window.location.href='admin_donors.jsp';</script>");
                    return;
                }
            }

            try (PreparedStatement pst = con.prepareStatement("UPDATE donor SET status=? WHERE id=?")) {
                pst.setString(1, st);
                pst.setInt(2, id);
                pst.executeUpdate();
            }

            String msg = "D".equalsIgnoreCase(st) ? "Donor rejected successfully!" : "Donor accepted successfully!";
            out.println("<script>alert('" + msg + "');window.location.href='admin_donors.jsp';</script>");

        } catch (Exception e) {
            e.printStackTrace();
            out.println("<script>alert('Error updating donor status!');window.location.href='admin_donors.jsp';</script>");
        }
    }
}
