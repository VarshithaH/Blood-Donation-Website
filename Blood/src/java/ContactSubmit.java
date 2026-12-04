
import db.dbconfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/contact-submit")
public class ContactSubmit extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");

        String name    = req.getParameter("name");
        String email   = req.getParameter("email");
        String phone   = req.getParameter("phone");
        String message = req.getParameter("message");

        if (name == null || name.trim().isEmpty() ||
            message == null || message.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/contact.jsp?msg=invalid");
            return;
        }

        try (Connection con = new dbconfig().getConnection();
             PreparedStatement pst = con.prepareStatement(
                 "INSERT INTO contact_message (name, email, phone, message) VALUES (?,?,?,?)")) {

            pst.setString(1, name.trim());
            pst.setString(2, (email == null || email.trim().isEmpty()) ? null : email.trim());
            pst.setString(3, (phone == null || phone.trim().isEmpty()) ? null : phone.trim());
            pst.setString(4, message.trim());
            pst.executeUpdate();

            resp.sendRedirect(req.getContextPath() + "/contact.jsp?msg=sent");
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/contact.jsp?msg=error");
        }
    }
}
