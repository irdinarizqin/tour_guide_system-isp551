<%-- 
    Document   : AddPackageForm
    Created on : Dec 14, 2026, 4:44:50 PM
    Author     : irdin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String esc(String val) {
        if (val == null) return "";
        return val
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
    private String escHtml(String val) {
        return esc(val);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Package - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <style>
        .field-error {
            color: #dc2626;
            font-size: 12px;
            margin-top: 4px;
            display: none;
        }
        .form-control.is-invalid {
            border-color: #dc2626;
            background-color: #fef2f2;
        }
        .char-counter {
            font-size: 11px;
            color: #6b7280;
            text-align: right;
            margin-top: 4px;
        }
    </style>
    <script>
        function updateCounter(textareaId, counterId, maxLen) {
            const el = document.getElementById(textareaId);
            const out = document.getElementById(counterId);
            if (!el || !out) return;
            const len = el.value.length;
            out.innerText = len + '/' + maxLen;
            out.style.color = len > maxLen ? '#dc2626' : '#6b7280';
        }

        function validatePackageForm(form) {
            let valid = true;
            const banner = document.getElementById('clientValidationBanner');
            const requiredFields = form.querySelectorAll('[data-required="true"]');

            requiredFields.forEach(field => {
                const errEl = document.getElementById('err_' + field.name);
                const val = (field.value || '').trim();
                const isPriceInvalid = field.name === 'price' && (val === '' || Number(val) <= 0);
                const isEmpty = val === '';

                if (isEmpty || isPriceInvalid) {
                    valid = false;
                    field.classList.add('is-invalid');
                    if (errEl) {
                        errEl.innerText = field.dataset.errMsg || 'This field is required.';
                        errEl.style.display = 'block';
                    }
                } else {
                    field.classList.remove('is-invalid');
                    if (errEl) {
                        errEl.style.display = 'none';
                    }
                }
            });

            if (banner) {
                banner.style.display = valid ? 'none' : 'block';
                if (!valid) {
                    banner.innerText = 'Please complete all required fields highlighted below before creating the package.';
                }
            }

            if (!valid) {
                const firstInvalid = form.querySelector('.is-invalid');
                if (firstInvalid) firstInvalid.focus();
            }
            return valid;
        }

        document.addEventListener('DOMContentLoaded', function () {
            updateCounter('pkgDesc', 'descCount', 1000);
            updateCounter('pkgItin', 'itinCount', 2000);

            document.querySelectorAll('#addPackageForm [data-required="true"]').forEach(field => {
                const clearErr = () => {
                    const errEl = document.getElementById('err_' + field.name);
                    if ((field.value || '').trim() !== '') {
                        field.classList.remove('is-invalid');
                        if (errEl) errEl.style.display = 'none';
                    }
                };
                field.addEventListener('input', clearErr);
                field.addEventListener('change', clearErr);
            });
        });
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/AdminDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/TourPackageForm" class="active">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportForm">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Kamini" %>
                    (<%= session.getAttribute("userEmail") != null ? escHtml(session.getAttribute("userEmail").toString()) : "kamini@gmail.com" %>)
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar"><h1>Add New Tour Package</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= esc(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= esc(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>
            <div id="clientValidationBanner" class="alert-banner alert-red" style="display:none;"></div>

            <div style="margin-bottom: 14px;">
                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">&larr; Back to Packages</a>
            </div>

            <div class="panel-card" style="max-width: 780px;">
                <h3 style="margin-bottom: 14px;">Add New Tour Package</h3>
                <form id="addPackageForm" action="<%= request.getContextPath() %>/TourPackageForm" method="post" onsubmit="return validatePackageForm(this);" novalidate>
                    <input type="hidden" name="action" value="create">

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                        <div class="form-group">
                            <label>Package Name*</label>
                            <input type="text" name="tourName" class="form-control" placeholder="e.g. Langkawi Island Hopping" data-required="true" data-err-msg="Package name is required.">
                            <div id="err_tourName" class="field-error"></div>
                        </div>

                        <div class="form-group">
                            <label>Destination*</label>
                            <input type="text" name="destination" class="form-control" placeholder="e.g. Langkawi, Kedah" data-required="true" data-err-msg="Destination is required.">
                            <div id="err_destination" class="field-error"></div>
                        </div>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px;">
                        <div class="form-group">
                            <label>Price (RM)*</label>
                            <input type="number" step="0.01" min="0.01" name="price" class="form-control" placeholder="0.00" data-required="true" data-err-msg="Enter a valid price greater than 0.">
                            <div id="err_price" class="field-error"></div>
                        </div>
                        <div class="form-group">
                            <label>Duration*</label>
                            <input type="text" name="duration" class="form-control" placeholder="e.g. 3 Days 2 Nights" data-required="true" data-err-msg="Duration is required.">
                            <div id="err_duration" class="field-error"></div>
                        </div>
                        <div class="form-group">
                            <label>Status*</label>
                            <select name="status" class="form-control">
                                <option value="ACTIVE">Active</option>
                                <option value="INACTIVE">Inactive</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Category*</label>
                        <select name="category" class="form-control">
                            <option value="Nature & Adventure">Nature &amp; Adventure</option>
                            <option value="Beach & Island">Beach &amp; Island</option>
                            <option value="City & Sightseeing">City &amp; Sightseeing</option>
                            <option value="Cultural & Heritage">Cultural &amp; Heritage</option>
                        </select>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                        <div class="form-group">
                            <label>Description*</label>
                            <textarea id="pkgDesc" name="description" class="form-control" rows="4" maxlength="1000" placeholder="Highlight key attractions and inclusions..." data-required="true" data-err-msg="Description is required." oninput="updateCounter('pkgDesc', 'descCount', 1000)"></textarea>
                            <div style="display:flex;justify-content:space-between;align-items:center;">
                                <div id="err_description" class="field-error"></div>
                                <div id="descCount" class="char-counter" style="margin-left:auto;">0/1000</div>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Itinerary*</label>
                            <textarea id="pkgItin" name="itinerary" class="form-control" rows="4" maxlength="2000" placeholder="Day 1: Arrival and check-in..." data-required="true" data-err-msg="Itinerary is required." oninput="updateCounter('pkgItin', 'itinCount', 2000)"></textarea>
                            <div style="display:flex;justify-content:space-between;align-items:center;">
                                <div id="err_itinerary" class="field-error"></div>
                                <div id="itinCount" class="char-counter" style="margin-left:auto;">0/2000</div>
                            </div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Package Image</label>
                        <input type="file" name="imageFile" class="form-control" accept="image/*">
                    </div>

                    <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:16px;">
                        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Cancel</a>
                        <button type="submit" class="btn btn-primary">Create Package</button>
                    </div>
                </form>
            </div>
        </div>
    </main>
</div>
</body>
</html>