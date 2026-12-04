<!DOCTYPE html>
<html lang="en">

<head>
    <%@include file="header.jsp" %>
    <style>
        body {
            background-image: url('blood5.jpg');
            background-repeat: no-repeat;
            background-size: 120%;
            background-position: center;
            padding-bottom: 50px;
            font-family: 'Arial', sans-serif;
        }

        .info-section {
            background: rgba(255, 255, 255, 0.92);
            border-radius: 12px;
            padding: 40px 30px;
            max-width: 1100px;
            margin: 30px auto;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            line-height: 1.8;
        }

        .info-section h2 {
            color: #d90429;
            font-weight: 700;
            text-align: center;
            margin-bottom: 20px;
        }

        .info-section p {
            color: #333;
            font-size: 1.05em;
            text-align: justify;
        }

        .highlight {
            color: #d90429;
            font-weight: 600;
        }

        .join-banner {
            background-color: #d90429;
            color: white;
            text-align: center;
            padding: 25px 10px;
            margin-top: 40px;
            border-radius: 8px;
        }

        .join-banner h3 {
            font-size: 1.8em;
            margin-bottom: 10px;
        }

        .join-banner a {
            background: #fff;
            color: #d90429;
            padding: 10px 18px;
            border-radius: 6px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .join-banner a:hover {
            background: #f8d7da;
        }
    </style>
</head>

<body>
    <!-- Page Header Start -->
    <div class="container-fluid py-5" style="background-color: transparent !important;">
        <div class="container text-center py-5">
            <h1 class="display-2 mb-4 animated slideInDown" style="color: black;">About Us</h1>
            <p class="lead animated fadeInUp" style="max-width: 850px; margin: 0 auto; color: black;">
                Welcome to <strong>BloodHelp</strong> ? a trusted platform committed to saving lives through voluntary blood donation.
                Our goal is to create a seamless connection between donors and patients during medical emergencies.
            </p>
            <p class="mt-3 animated fadeInUp" style="max-width: 800px; margin: 0 auto; color: black;">
                We believe that every drop counts. By registering as a donor or searching for one nearby, you become part of a life-saving network.
                Whether it?s a critical surgery, an accident, or someone battling a disease, your support makes a difference.
            </p>
            <p class="mt-3 animated fadeInUp" style="max-width: 800px; margin: 0 auto; color: black;">
                Operating primarily in Karnataka, our service is free, easy to use, and open to all. Join us in spreading awareness and building a strong community of donors.
                Together, we can save more lives.
            </p>
        </div>
    </div>
    <!-- Page Header End -->


    <!-- Additional Information Section -->
    <section class="info-section">
        <h2>More About Our Mission</h2>
        <p>
            <span class="highlight">BloodHelp</span> was founded with a simple vision ? to ensure that no one struggles to find blood in times of need.
            Every year, countless lives are lost due to delays in locating suitable donors. Our platform bridges that gap by maintaining a
            constantly updated database of verified donors across multiple blood groups.
        </p>

        <p>
            Our system prioritizes <span class="highlight">accuracy, transparency, and accessibility</span>. Once registered, donors can easily update
            their availability and health status, while hospitals and individuals can connect instantly with the nearest eligible donors.
        </p>

        <p>
            In addition to connecting donors and recipients, we also aim to raise awareness about the importance of regular blood donation.
            A single donation can save up to <strong>three lives</strong> ? imagine the impact if every eligible person donates just twice a year!
        </p>

        <p>
            We are continuously improving our portal with real-time tracking, SMS notifications, and AI-assisted donor recommendations
            to make blood availability faster and more reliable than ever before.
        </p>

        <div class="join-banner">
            <h3>Be a Part of Our Life-Saving Journey!</h3>
            <a href="regdonar.jsp">Register as a Donor</a>
        </div>
    </section>

    <%@include file="footer.jsp" %>
</body>

</html>
