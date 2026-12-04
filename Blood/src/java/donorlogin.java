
import db.dbconfig;
import java.io.IOException;
import java.io.PrintWriter;
import java.security.MessageDigest;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/donorlogin")
public class donorlogin extends HttpServlet {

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
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html; charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String phno = req.getParameter("phno");
        String pw = req.getParameter("pw");

        if (phno == null || pw == null) {
            out.println("<script>alert('Missing phone/password');window.location.href='donorlogin.jsp';</script>");
            return;
        }

        try (Connection con = new dbconfig().getConnection();
                PreparedStatement pst = con.prepareStatement(
                        "SELECT id, password_hash, status FROM donor WHERE phno=? LIMIT 1")) {

            pst.setString(1, phno.trim());
            try (ResultSet rs = pst.executeQuery()) {
                if (!rs.next()) {
                    out.println("<script>alert('Phone not found');window.location.href='donorlogin.jsp';</script>");
                    return;
                }

                String hash = rs.getString("password_hash");
                String st = rs.getString("status");
                int donorId = rs.getInt("id");

                if (!"A".equalsIgnoreCase(st)) {
                    out.println("<script>alert('Your account is not approved yet.');window.location.href='donorlogin.jsp';</script>");
                    return;
                }

                String entered = sha256Hex(pw);
                if (!entered.equalsIgnoreCase(hash)) {
                    out.println("<script>alert('Incorrect password');window.location.href='donorlogin.jsp';</script>");
                    return;
                }

                // success
                HttpSession session = req.getSession(true);
                session.setAttribute("donor_id", donorId);
                resp.sendRedirect("donordashboard.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.println("<script>alert('Login error');window.location.href='donorlogin.jsp';</script>");
        }
    }
}
