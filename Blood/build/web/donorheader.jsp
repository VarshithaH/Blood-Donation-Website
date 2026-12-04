<!DOCTYPE html>
<html lang="en">

    <head>
        <meta charset="utf-8">
        <title>Blood Donation Website</title>
        <meta content="width=device-width, initial-scale=1.0" name="viewport">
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
        <style>
            html, body {
                margin: 0;
                padding: 0;
                height: 100%;
            }

            .fullscreen-image {
                width: 100vw;
                height: 100vh;
                object-fit: cover;
                display: block;
            }
            .navbar a,
            .navbar a:hover {
                text-decoration: none !important;
            }
            .navbar-nav .nav-link:hover {
                text-decoration: none !important;
                color: #b30000 !important; /* optional: gives nice darker red hover */
            }
        </style>
    </head>

    <body>
        <!-- Spinner Start -->
        <div id="spinner" class="show position-fixed translate-middle w-100 vh-100 top-50 start-50 d-flex align-items-center justify-content-center">
            <div class="spinner-grow text-primary" role="status"></div>
        </div>
        <!-- Spinner End -->

        <!-- Navbar Start -->
        <div class="container-fluid bg-white py-1">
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
                            <a href="donordashboard.jsp" class="nav-item nav-link text-danger">Home</a>
                            <a href="donor_add_history.jsp" class="nav-item nav-link text-danger">Update History</a>
                            <a href="donor_history.jsp" class="nav-item nav-link text-danger">My History</a>
                            <a href="donorlogin.jsp" class="nav-item nav-link text-danger">Logout</a>
                        </div>
                    </div>

                    <!-- Right Side: Contact Info and Icons -->
                    <div class="d-none d-xl-flex align-items-center gap-4">
                        <div class="d-flex gap-2">
                            <a href="https://www.facebook.com/" class="bg-light btn btn-sm-square rounded-circle"><i class="fab fa-facebook-f text-primary"></i></a>
                            <a href="https://www.instagram.com/" class="bg-light btn btn-sm-square rounded-circle"><i class="fab fa-instagram text-primary"></i></a>
                            <a href="https://www.twitter.com/" class="bg-light btn btn-sm-square rounded-circle"> <i class="fab fa-twitter text-primary"></i></a>
                        </div>
                    </div>
                </nav>
            </div>
        </div>
        <!-- Navbar End -->
    </body>
</html>
