<%-- 
    Document   : admin
    Created on : 15 Sep, 2025, 8:28:00 PM
    Author     : Dell
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Admin Page</title>
        <link rel="stylesheet" href="css/style.css">
        <meta content="" name="keywords">
        <meta content="" name="description">

        <!-- Google Web Fonts -->
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Saira:wght@500;600;700&display=swap" rel="stylesheet"> 

        <!-- Icon Font Stylesheet -->
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.10.0/css/all.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.4.1/font/bootstrap-icons.css" rel="stylesheet">

        <!-- Libraries Stylesheet -->
        <link href="lib/animate/animate.min.css" rel="stylesheet">
        <link href="lib/owlcarousel/assets/owl.carousel.min.css" rel="stylesheet">

        <!-- Customized Bootstrap Stylesheet -->
        <link href="css/bootstrap.min.css" rel="stylesheet">

        <!-- Template Stylesheet -->
        <link href="css/style.css" rel="stylesheet">
    </head>
    <body>
        <!-- Navbar Start -->
        <div class="container-fluid bg-white py-2">
            <div class="container">
                <nav class="navbar navbar-expand-lg navbar-light d-flex align-items-center justify-content-between">
                    <!-- Left Side: Logo and Brand -->
                    <a href="index.html" class="navbar-brand d-flex align-items-center gap-1 mb-0">
                        <img src="blood6.jpg" alt="Logo" style="width: 50px; height: auto;">
                        <h1 class="text-danger fw-bold mb-0 fs-4">Blood Donation Portal</h1>
                    </a>

                    <!-- Toggle Button (Mobile) -->
                    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarCollapse">
                        <span class="navbar-toggler-icon"></span>
                    </button>

                    <!-- Center: Navbar Links -->
                    <div class="collapse navbar-collapse flex-grow-1 justify-content-center" id="navbarCollapse">
                        <div class="navbar-nav align-items-center">
                            <a href="index.html" class="nav-item nav-link text-danger">Home</a>
                            <a href="about.jsp" class="nav-item nav-link text-danger">About</a>
                            <a href="searchblood.jsp" class="nav-item nav-link text-danger">Recipient</a>
                            <a href="admin.jsp" class="nav-item nav-link text-danger">Admin</a>
                            <div class="nav-item dropdown">
                                <a href="#" class="nav-link dropdown-toggle text-danger" data-bs-toggle="dropdown">Donar</a>
                                <div class="dropdown-menu">
                                    <a href="regdonar.jsp" class="dropdown-item text-danger">Register</a>
                                    <a href="donorlogin.jsp" class="dropdown-item text-danger">Login</a>
                                </div>
                            </div>
                            <a href="contact.jsp" class="nav-item nav-link text-danger">Contact</a>
                        </div>
                    </div>

                    <!-- Right Side: Contact Info and Icons -->
                    <div class="d-none d-xl-flex align-items-center gap-4">
                        <!-- Social Icons -->
                        <div class="d-flex gap-2">
                            <a href="https://www.facebook.com/" class="bg-light btn btn-sm-square rounded-circle"><i class="fab fa-facebook-f text-primary"></i></a>
                            <a href="https://www.instagram.com/" class="bg-light btn btn-sm-square rounded-circle"><i class="fab fa-instagram text-primary"></i></a>
                            <a href="https://www.twitter.com/" class="btn-light nav-fill btn btn-square rounded-circle me-2"> <i class="fab fa-twitter text-primary"></i></a>
                        </div>
                    </div>
                </nav>
            </div>
        </div>
        <!-- Navbar End -->

        <!-- Admin Login Form Start -->
        <hr style="color: #133592; height: 10px">
        <div class="container py-5">
            <div class="row justify-content-center">
                <div class="col-md-6">
                    <div class="bg-white p-5 rounded shadow">
                        <h2 class="text-center text-danger mb-4">Admin Login</h2>
                        <form action="admindb" method="post">
                            <div class="mb-3">
                                <label for="username" class="form-label text-danger">UserName</label>
                                <input type="text" name="name" class="form-control" id="username" placeholder="Enter UserName" required>
                            </div>
                            <div class="mb-3">
                                <label for="password" class="form-label text-danger">PassWord</label>
                                <input type="password" name="pass" class="form-control" id="password" placeholder="Enter PassWord" required>
                            </div>
                            <div class="d-grid">
                                <button type="submit" name="login" value="Login" class="btn btn-danger">Login</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <!-- Admin Login Form End -->

        
<br>
<br>
<br>
<br>
<%@include file="footer.jsp" %>
    </body>
</html>
