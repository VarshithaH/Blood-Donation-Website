import db.dbconfig;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/searchDonors")
public class searchDonors extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html; charset=UTF-8");

        String bg = request.getParameter("bg");  // optional
        String q  = request.getParameter("q");   // optional (area/city/state/pincode)

        List<Map<String, String>> donors = new ArrayList<>();
        SimpleDateFormat outFmt = new SimpleDateFormat("dd-MM-yyyy");

        try (Connection con = new dbconfig().getConnection()) {
            StringBuilder sql = new StringBuilder(
                "SELECT d.id, d.name, d.bg, d.phno, d.area, d.city, d.state, d.pincode, " +
                " (SELECT COUNT(*) FROM donorhistory h WHERE h.donor_id=d.id) AS donation_count, " +
                " (SELECT MAX(h.donation_date) FROM donorhistory h WHERE h.donor_id=d.id) AS last_donation " +
                "FROM donor d WHERE d.status='A' "
            );

            List<Object> params = new ArrayList<>();

            if (bg != null && !bg.trim().isEmpty()) {
                sql.append(" AND d.bg = ? ");
                params.add(bg.trim());
            }

            if (q != null && !q.trim().isEmpty()) {
                String qq = q.trim();
                boolean looksPin = qq.matches("^\\d{6}$");
                sql.append(" AND (d.city LIKE ? OR d.area LIKE ? OR d.state LIKE ? ");
                params.add("%" + qq + "%");
                params.add("%" + qq + "%");
                params.add("%" + qq + "%");
                if (looksPin) {
                    sql.append(" OR d.pincode = ? ");
                    params.add(qq);
                } else {
                    sql.append(" OR d.pincode LIKE ? ");
                    params.add("%" + qq + "%");
                }
                sql.append(")");
            }

            sql.append(" ORDER BY d.name ASC");

            PreparedStatement pst = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) pst.setObject(i + 1, params.get(i));

            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                Map<String, String> d = new HashMap<>();
                d.put("id",      String.valueOf(rs.getInt("id")));
                d.put("name",    rs.getString("name"));
                d.put("bg",      rs.getString("bg"));
                d.put("phno",    rs.getString("phno"));
                d.put("area",    rs.getString("area"));
                d.put("city",    rs.getString("city"));
                d.put("state",   rs.getString("state"));
                d.put("pincode", rs.getString("pincode"));
                d.put("donation_count", String.valueOf(rs.getInt("donation_count")));

                // ✅ disambiguated type here
                java.sql.Date last = rs.getDate("last_donation");
                d.put("last_donation", last == null ? "-" : outFmt.format(last));

                donors.add(d);
            }

            rs.close();
            pst.close();
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "Error while searching donors: " + e.getMessage());
        }

        request.setAttribute("donors", donors);
        RequestDispatcher rd = request.getRequestDispatcher("searchblood.jsp");
        rd.forward(request, response);
    }
}
