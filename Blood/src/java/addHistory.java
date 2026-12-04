import db.dbconfig;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/addHistory")
public class addHistory extends HttpServlet {

    private static String nz(String s) { return s == null ? "" : s.trim(); }
    private static String clip(String s, int max) {
        if (s == null) return "";
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html; charset=UTF-8");
        PrintWriter out = resp.getWriter();

        // ---- Auth check ----
        HttpSession session = req.getSession(false);
        Integer donorId = (session == null) ? null : (Integer) session.getAttribute("donor_id");
        if (donorId == null || donorId.intValue() == 0) {
            out.println("<script>alert('Please login first');window.location.href='regdonar.jsp';</script>");
            return;
        }

        // ---- Read & sanitize inputs (names from your form) ----
        String bg            = clip(nz(req.getParameter("bg")), 5);                 // e.g., "A+"
        String donationDateS = nz(req.getParameter("donation_date"));               // yyyy-MM-dd
        String hospital      = clip(nz(req.getParameter("hospital")), 120);
        String remarks       = clip(nz(req.getParameter("remarks")), 250);

        // NEW fields
        String recipientName = clip(nz(req.getParameter("recipient_name")), 120);   // optional
        String purpose       = clip(nz(req.getParameter("purpose")), 120);          // optional

        // ---- Validate ----
        if (bg.isEmpty() || hospital.isEmpty() || donationDateS.isEmpty()) {
            resp.sendRedirect("donor_add_history.jsp?msg=error");
            return;
        }

        LocalDate donationDate;
        try {
            donationDate = LocalDate.parse(donationDateS); // expects yyyy-MM-dd
        } catch (DateTimeParseException ex) {
            resp.sendRedirect("donor_add_history.jsp?msg=error");
            return;
        }

        // no future dates
        if (donationDate.isAfter(LocalDate.now())) {
            resp.sendRedirect("donor_add_history.jsp?msg=error");
            return;
        }

        // ---- Insert ----
        String sql = "INSERT INTO donorhistory "
                   + "(donor_id, donation_date, blood_group, recipient_name, purpose, hospital_name, remarks) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = new dbconfig().getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setInt(1, donorId.intValue());
            pst.setDate(2, Date.valueOf(donationDate));
            pst.setString(3, bg);
            pst.setString(4, recipientName.isEmpty() ? null : recipientName);
            pst.setString(5, purpose.isEmpty() ? null : purpose);
            pst.setString(6, hospital);
            pst.setString(7, remarks.isEmpty() ? null : remarks);

            pst.executeUpdate();
            resp.sendRedirect("donor_add_history.jsp?msg=added");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("donor_add_history.jsp?msg=error");
        }
    }
}
