<%-- 
    Document   : UpdatePackageForm
    Created on : Dec 14, 2026, 4:45:23 PM
    Author     : irdin
--%>

<%@page import="java.util.List"%>
<%@page import="model.TourPackage"%>
<%@page import="dao.TourPackageDA"%>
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
<%
    TourPackage pkg = (TourPackage) request.getAttribute("pkg");
    String rawId = request.getParameter("packageId");
    if (pkg == null && rawId != null && !rawId.trim().isEmpty()) {
        try {
            String targetId = rawId.trim();
            TourPackageDA dao = new TourPackageDA();
            List<TourPackage> allPkgs = dao.findPackages(null, null, null, false);
            if (allPkgs != null) {
                for (TourPackage item : allPkgs) {
                    if (targetId.equalsIgnoreCase(item.getPackageId())) {
                        pkg = item;
                        break;
                    }
                }
            }
        } catch (Exception ignored) {
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Update Package - Explore Malaysia with Kamini</title>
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

        function validateUpdateForm(form) {
            let valid = true;
            const banner = document.getElementById('updateValidationBanner');
            const requiredFields = form.querySelectorAll('[data-required="true"]');

            requiredFields.forEach(field => {
                const errEl = document.getElementById('err_' + field.name);
                const val = (field.value || '').trim();
                const isPriceInvalid = field.name === 'price' && (val === '' || Number(val) < 0);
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
                    banner.innerText = 'Please check the highlighted required fields before saving changes.';
                }
            }

            if (!valid) {
                const firstInvalid = form.querySelector('.is-invalid');
                if (firstInvalid) firstInvalid.focus();
            }
            return valid;
        }

        document.addEventListener('DOMContentLoaded', function () {
            updateCounter('editPkgDesc', 'editDescCount', 1000);
            updateCounter('editPkgItin', 'editItinCount', 2000);

            document.querySelectorAll('#updatePackageForm [data-required="true"]').forEach(field => {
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
        <header class="topbar"><h1>Update Tour Package</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= esc(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= esc(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>
            <div id="updateValidationBanner" class="alert-banner alert-red" style="display:none;"></div>

            <div style="margin-bottom: 14px;">
                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">&larr; Back to Packages</a>
            </div>

            <% if (pkg != null) { %>
                <div class="panel-card" style="max-width: 780px;">
                    <h3 style="margin-bottom: 14px;">Edit Tour Package #<%= esc(pkg.getPackageId()) %></h3>
                    <form id="updatePackageForm" action="<%= request.getContextPath() %>/TourPackageForm" method="post" onsubmit="return validateUpdateForm(this);" novalidate>
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="packageId" value="<%= esc(pkg.getPackageId()) %>">

                        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                            <div class="form-group">
                                <label>Package Name*</label>
                                <input type="text" name="tourName" value="<%= esc(pkg.getTourName()) %>" class="form-control" data-required="true" data-err-msg="Package name is required." required>
                                <div id="err_tourName" class="field-error"></div>
                            </div>

                            <div class="form-group">
                                <label>Destination*</label>
                                <input type="text" name="destination" value="<%= esc(pkg.getDestination()) %>" class="form-control" data-required="true" data-err-msg="Destination is required." required>
                                <div id="err_destination" class="field-error"></div>
                            </div>
                        </div>

                        <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px;">
                            <div class="form-group">
                                <label>Price (RM)*</label>
                                <input type="number" step="0.01" min="0" name="price" value="<%= esc(String.valueOf(pkg.getPrice())) %>" class="form-control" data-required="true" data-err-msg="Enter a valid price." required>
                                <div id="err_price" class="field-error"></div>
                            </div>
                            <div class="form-group">
                                <label>Duration*</label>
                                <input type="text" name="duration" value="<%= esc(pkg.getDuration()) %>" class="form-control" data-required="true" data-err-msg="Duration is required." required>
                                <div id="err_duration" class="field-error"></div>
                            </div>
                            <div class="form-group">
                                <label>Status*</label>
                                <select name="status" class="form-control">
                                    <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(pkg.getStatus()) ? "selected" : "" %>>Active</option>
                                    <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(pkg.getStatus()) ? "selected" : "" %>>Inactive</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Category*</label>
                            <select name="category" class="form-control">
                                <option value="Nature & Adventure" <%= "Nature & Adventure".equals(pkg.getCategory()) ? "selected" : "" %>>Nature &amp; Adventure</option>
                                <option value="Beach & Island" <%= "Beach & Island".equals(pkg.getCategory()) ? "selected" : "" %>>Beach &amp; Island</option>
                                <option value="City & Sightseeing" <%= "City & Sightseeing".equals(pkg.getCategory()) ? "selected" : "" %>>City &amp; Sightseeing</option>
                                <option value="Cultural & Heritage" <%= "Cultural & Heritage".equals(pkg.getCategory()) ? "selected" : "" %>>Cultural &amp; Heritage</option>
                            </select>
                        </div>

                        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                            <div class="form-group">
                                <label>Description*</label>
                                <textarea id="editPkgDesc" name="description" class="form-control" rows="4" maxlength="1000" data-required="true" data-err-msg="Description is required." oninput="updateCounter('editPkgDesc', 'editDescCount', 1000)" required><%= esc(pkg.getDescription()) %></textarea>
                                <div style="display:flex;justify-content:space-between;align-items:center;">
                                    <div id="err_description" class="field-error"></div>
                                    <div id="editDescCount" class="char-counter" style="margin-left:auto;">0/1000</div>
                                </div>
                            </div>

                            <div class="form-group">
                                <label>Itinerary*</label>
                                <textarea id="editPkgItin" name="itinerary" class="form-control" rows="4" maxlength="2000" data-required="true" data-err-msg="Itinerary is required." oninput="updateCounter('editPkgItin', 'editItinCount', 2000)" required><%= esc(pkg.getItinerary()) %></textarea>
                                <div style="display:flex;justify-content:space-between;align-items:center;">
                                    <div id="err_itinerary" class="field-error"></div>
                                    <div id="editItinCount" class="char-counter" style="margin-left:auto;">0/2000</div>
                                </div>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Package Image</label>
                            <input type="file" name="imageFile" class="form-control" accept="image/*">
                        </div>

                        <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:16px;">
                            <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Cancel</a>
                            <button type="submit" class="btn btn-primary">Save Changes</button>
                        </div>
                    </form>
                </div>
            <% } else { %>
                <div class="panel-card" style="max-width: 780px;">
                    <p style="margin-bottom:12px;">Enter a Package ID to load its current details for editing.</p>
                    <form action="<%= request.getContextPath() %>/Packages/UpdatePackageForm.jsp" method="get" style="display:flex;gap:8px;align-items:center;">
                        <input type="text" name="packageId" class="form-control" style="max-width:220px;" placeholder="e.g. PKG001" required>
                        <button type="submit" class="btn btn-primary">Load Package</button>
                    </form>
                </div>
            <% } %>
        </div>
    </main>
</div>
</body>
</html>