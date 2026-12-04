<!DOCTYPE html>
<html lang="en">
    <head>
        <%@include file="header.jsp" %>
    </head>
    <body>
        <div class="container my-5">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <div class="bg-light p-5 rounded shadow-lg">
                        <h2 class="mb-4 text-center text-danger">Donor Registration Form</h2>

                        <form action="donordb" method="post" onsubmit="return checkPw();">
                            <div class="mb-3">
                                <label for="name" class="form-label text-danger">Full Name</label>
                                <input type="text" class="form-control" id="name" name="name" placeholder="Enter full name" required>
                            </div>

                            <div class="mb-3">
                                <label for="dob" class="form-label text-danger">Date of Birth</label>
                                <input type="date" class="form-control" id="dob" name="dob" required>
                                <div class="form-text">You must be between 18 and 65 years old.</div>
                            </div>


                            <div class="mb-3">
                                <label for="weight" class="form-label text-danger">Weight</label>
                                <input type="number" class="form-control" id="weight" name="weight" placeholder="Enter weight" required min="50">
                            </div>

                            <!-- Health Screening -->
                            <div class="mb-3">
                                <label class="form-label text-danger d-block">Health Screening (last 6/12 months)</label>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="radio" name="health_screened" id="hsYes" value="Y" required>
                                    <label class="form-check-label" for="hsYes">Yes</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="radio" name="health_screened" id="hsNo" value="N" required>
                                    <label class="form-check-label" for="hsNo">No</label>
                                </div>
                                <div class="form-text">This helps the admin decide faster.</div>
                            </div>

                            <div class="mb-3">
                                <label for="bloodGroup" class="form-label text-danger">Blood Group</label>
                                <select class="form-select" id="bloodGroup" name="bg" required>
                                    <option selected disabled>Select blood group</option>
                                    <option value="A+">A+</option><option value="A-">A-</option>
                                    <option value="B+">B+</option><option value="B-">B-</option>
                                    <option value="AB+">AB+</option><option value="AB-">AB-</option>
                                    <option value="O+">O+</option><option value="O-">O-</option>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label for="phone" class="form-label text-danger">Phone Number</label>
                                <input type="tel" class="form-control" id="phone" name="phno"
                                       placeholder="Enter phone number" required pattern="[0-9]{10}">
                                <div class="form-text">Enter 10-digit phone number</div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-danger">Area / Locality</label>
                                <input type="text" class="form-control" name="area" placeholder="e.g. MG Road" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-danger">City</label>
                                <input type="text" class="form-control" name="city" placeholder="e.g. Bengaluru" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-danger">State</label>
                                <input type="text" class="form-control" name="state" placeholder="e.g. Karnataka" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-danger">Pincode</label>
                                <input type="text" class="form-control" name="pincode" placeholder="6-digit Pincode"
                                       pattern="^\d{6}$" required>
                                <div class="form-text">Enter valid 6-digit Indian PIN (e.g., 560001)</div>
                            </div>
                            
                             <!-- NEW: Password + Confirm -->
                            <div class="mb-3">
                                <label class="form-label text-danger">Password</label>
                                <input type="password" class="form-control" name="pw"
                                       minlength="6" maxlength="64" required
                                       placeholder="At least 6 characters">
                            </div>
                            <div class="mb-3">
                                <label class="form-label text-danger">Confirm Password</label>
                                <input type="password" class="form-control" name="cpw"
                                       minlength="6" maxlength="64" required
                                       placeholder="Re-enter password">
                            </div>

                            <div class="d-grid mt-4">
                                <button type="submit" class="btn btn-danger">Register as Donor</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
        <script>
                    // Set min/max for 18?65 years
                            (function setDobBounds() {
                            const dob = document.getElementById('dob');
                                    const today = new Date();
                                    function fmt(d) {
                                    return d.toISOString().slice(0, 10);
                                    }

                            // Max = today - 18y
                            const max = new Date(today);
                                    max.setFullYear(max.getFullYear() - 18);
                                    // Min = today - 65y
                                    const min = new Date(today);
                                    min.setFullYear(min.getFullYear() - 65);
                                    dob.max = fmt(max);
                                    dob.min = fmt(min);
                            })();
                            // Extend your existing submit check
                                    function checkPw() {
                                    const pw = document.querySelector('input[name="pw"]').value;
                                            const cpw = document.querySelector('input[name="cpw"]').value;
                                            if (pw !== cpw) { alert("Passwords do not match."); return false; }

                                    // DOB range validate again (in case browser skips)
                                    const dob = document.getElementById('dob').value;
                                            if (!dob) return false;
                                            const birth = new Date(dob);
                                            const today = new Date();
                                            let age = today.getFullYear() - birth.getFullYear();
                                            const m = today.getMonth() - birth.getMonth();
                                            if (m < 0 || (m === 0 && today.getDate() < birth.getDate())) age--;
                                            if (age < 18 || age > 65) {
                                    alert("Age must be between 18 and 65.");
                                            return false;
                                    }

                                    return true;
                                    }
        </script>


        <script>
                            function checkPw() {
                            const pw = document.querySelector('input[name="pw"]').value;
                                    const cpw = document.querySelector('input[name="cpw"]').value;
                                    if (pw !== cpw) {
                            alert("Passwords do not match.");
                                    return false;
                            }
                            return true;
                            }
        </script>

        <%@include file="footer.jsp" %>
    </body>
</html>
