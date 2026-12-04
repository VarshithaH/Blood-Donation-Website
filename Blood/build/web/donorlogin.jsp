<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Donor Login Page</title>
        <%@include file="header.jsp" %>
        <style>
            .login-container{
                max-width:420px;margin:60px auto;background:#fff;padding:24px;border-radius:10px;
                box-shadow:0 6px 20px rgba(0,0,0,.12); text-align:center;
            }
            .login-container input{width:100%;margin:8px 0;padding:10px;border:1px solid #ccc;border-radius:6px;}
            .login-container input[type=submit]{background:#dc3545;color:#fff;border:none;cursor:pointer;}
            .login-container input[type=submit]:hover{background:#b52a35;}
            .note{color:#777;margin-top:8px;}
        </style>
    </head>
    <body>

        <div class="login-container">
            <h2>Donor Login</h2>

            <form action="donorlogin" method="post">
                <input type="text" name="phno" placeholder="Enter 10-Digit Phone Number" required>
                <input type="password" name="pw" placeholder="Enter Password" required>
                <input type="submit" value="Login">
            </form>

            <div class="note">Only approved donors can login</div>
        </div>

        <%@include file="footer.jsp" %>
    </body>
</html>
