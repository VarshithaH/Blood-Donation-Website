<!DOCTYPE html>
<html lang="en">
<head>
    <%@include file="header.jsp" %>
</head>
<body>

<hr style="color: #133592; height: 10px">

<div class="container-fluid" style="background-color: red; width: 700px; padding: 20px;">
    <div class="container text-center py-5" >
        <h1 class="display-2 text-white mb-4 animated slideInDown">Contact Us</h1>
        <nav aria-label="breadcrumb animated slideInDown"></nav>
    </div>
</div>

<%
    String msg = request.getParameter("msg");
    if ("sent".equals(msg)) {
%>
<script>alert("Thanks! Your message was sent.");</script>
<% } else if ("invalid".equals(msg)) { %>
<script>alert("Please fill your name and message.");</script>
<% } else if ("error".equals(msg)) { %>
<script>alert("Sorry, we couldn't send your message. Please try again.");</script>
<% } %>

<div class="container-fluid py-5 mb-5">
    <div class="container">
        <div class="contact-detail position-relative p-5">
            <div class="row g-5 mb-5 justify-content-center">
                <!-- your three contact cards unchanged -->
            </div>

            <div class="row g-5">
                <!-- MAP (unchanged) -->
                <div class="col-lg-6 wow fadeIn" data-wow-delay=".3s">
                    <div class="p-5 h-100 rounded contact-map">
                        <iframe class="rounded w-100 h-100"
                                src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3025.4710403339755!2d-73.82241512404069!3d40.685622471397615!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x89c26749046ee14f%3A0xea672968476d962c!2s123rd%20St%2C%20Queens%2C%20NY%2C%20USA!5e0!3m2!1sen!2sbd!4v1686493221834!5m2!1sen!2sbd"
                                style="border:0;" allowfullscreen="" loading="lazy"
                                referrerpolicy="no-referrer-when-downgrade"></iframe>
                    </div>
                </div>

                <!-- FORM (wired to servlet) -->
                <div class="col-lg-6 wow fadeIn" data-wow-delay=".5s">
                    <form class="p-5 rounded contact-form"
                          action="${pageContext.request.contextPath}/contact-submit"
                          method="post" accept-charset="UTF-8">
                        <div class="mb-4">
                            <input type="text" class="form-control border-0 py-3" name="name" placeholder="Your Name" required>
                        </div>
                        <div class="mb-4">
                            <input type="email" class="form-control border-0 py-3" name="email" placeholder="Your Email">
                        </div>
                        <div class="mb-4">
                            <input type="text" class="form-control border-0 py-3" name="phone" placeholder="Your Number">
                        </div>
                        <div class="mb-4">
                            <textarea class="w-100 form-control border-0 py-3" rows="6" cols="10" name="message" placeholder="Your Feedback" required></textarea>
                        </div>
                        <div class="text-start">
                            <button class="btn bg-primary text-white py-3 px-5" type="submit">Feedback</button>
                        </div>
                    </form>
                </div>
            </div>

        </div>
    </div>
</div>

<%@include file="footer.jsp" %>
</body>
</html>
