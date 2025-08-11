<!--- Link to external CSS file --->
<link rel="stylesheet" type="text/css" href="style.css">

<!--- Department Array --->
<cfset departmentList = ["IT", "Accounting", "Payroll", "Finance"]>

<!--- API GET: Fetch Brand Data --->
<cfhttp url="https://www.chriscalver.com/myapp2/api/Brand" method="get" result="brandResult" />
<cfset brandData = deserializeJSON(brandResult.fileContent) />
<cfset brandCount = arrayLen(brandData)>

<!-- Forcefully clear form.editId on GET requests to hide Edit Member area after refresh -->
<cfif cgi.request_method EQ "GET">
    <cfset structDelete(form, "editId")>
</cfif>

<!--- Brand Table Display --->
<cfoutput>
<h1 class="header-flex">
    <a href="#cgi.script_name#" style="text-decoration:none;">
        <img src="https://cdn-icons-png.flaticon.com/512/9814/9814108.png" alt="ColdFusion Icon" class="header-img">
    </a>
    Employee API
</h1>
<table border="1" cellpadding="5" cellspacing="0">
    <tr>
        <!--- Table Headers: Move 'name' to the left and rename 'category' to 'Department' --->
        <th>Name</th>
        <cfset firstBrand = brandData[1]>
        <cfloop collection="#firstBrand#" item="col">
            <cfif col NEQ "name">
                <th>
                    <cfif col EQ "category">Department<cfelse>#col#</cfif>
                </th>
            </cfif>
        </cfloop>
        <th>Actions</th>
    </tr>
    <cfloop from="1" to="#brandCount#" index="i">
        <cfset brand = brandData[i]>
    <!--- Use DiceBear Adventurer cartoony avatar for each employee, seeded by name --->
    <cfset avatarSeed = replace(brand["name"], " ", "-", "all")>
    <cfset avatarUrl = "https://api.dicebear.com/6.x/adventurer/svg?seed=#avatarSeed#">
        <tr>
            <!--- Table Data: Move 'name' to the left and add avatar --->
            <td>
                <img src="https://cdn-icons-png.flaticon.com/512/149/149071.png" alt="user icon" style="height:20px;width:20px;vertical-align:middle;margin-right:6px;">
                #brand["name"]#
            </td>
            <cfloop collection="#brand#" item="col">
                <cfif col NEQ "name">
                    <td>#brand[col]#</td>
                </cfif>
            </cfloop>
            <td>
                <!--- Edit Button: triggers JS to show Edit Member section --->
                <button type="button" class="edit-btn" onclick="showEditMember('#brand.id#', '#brand.name#', '#brand.category#', '#brand.isActive#')">Edit</button>
                <!--- Delete Button --->
                <form method="post" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete this brand?');">
                    <input type="hidden" name="deleteIndex" value="#i#">
                    <input type="submit" value="Delete">
                </form>
            </td>
        </tr>
    </cfloop>
</table>
</cfoutput>

<script>
function toggleAddMember(show) {
    document.getElementById('addMemberForm').style.display = show ? 'block' : 'none';
    document.getElementById('addMemberBtn').style.display = show ? 'none' : 'inline-block';
    // Disable all edit buttons when add member is showing
    var edits = document.querySelectorAll('.edit-btn');
    edits.forEach(function(btn) {
        if (btn.textContent === 'Edit') {
            btn.disabled = show;
        }
    });
    // Disable Add Member button if Edit Member is showing
    var editMemberForm = document.getElementById('editMemberForm');
    if (editMemberForm && editMemberForm.style.display === 'block') {
        document.getElementById('addMemberBtn').disabled = true;
    } else {
        document.getElementById('addMemberBtn').disabled = false;
    }
}
function showEditMember(id, name, category, isActive) {
    document.getElementById('editMemberForm').style.display = 'block';
    document.getElementById('editId').value = id;
    document.getElementById('editName').value = name;
    document.getElementById('editCategory').value = category;
    document.getElementById('editIsActive').value = isActive;
    document.getElementById('addMemberBtn').disabled = true;
    // Disable all edit buttons except cancel
    var edits = document.querySelectorAll('.edit-btn');
    edits.forEach(function(btn) {
        if (btn.textContent === 'Edit') {
            btn.disabled = true;
        }
    });
}
function hideEditMember() {
    document.getElementById('editMemberForm').style.display = 'none';
    document.getElementById('addMemberBtn').disabled = false;
    // Enable all edit buttons
    var edits = document.querySelectorAll('.edit-btn');
    edits.forEach(function(btn) {
        if (btn.textContent === 'Edit') {
            btn.disabled = false;
        }
    });
}
window.onload = function() {
    hideEditMember(); // Always hide Edit Member area on page load/refresh
}
</script>

<!-- Add Member Toggle Button and Hidden Form -->
<cfif cgi.request_method EQ "POST" and structKeyExists(form, "editId")>
    <button type="button" class="edit-btn" id="addMemberBtn" style="margin-top:24px;" disabled>Add new Member</button>
<cfelse>
    <button type="button" class="edit-btn add-member-btn" id="addMemberBtn" onclick="toggleAddMember(true)">Add new Member</button>
    <div id="addMemberForm" style="display:none;">
        <h3>Add new Member</h3>
        <form method="post" class="add-form">
            <input type="hidden" name="addBrand" value="1">
            <table>
                <tr>
                    <td><strong>Name</strong></td>
                    <td><input type="text" name="name" required></td>
                </tr>
                <tr>
                    <td><strong>Department</strong></td>
                    <td>
                        <cfoutput>
                        <select name="category" required>
                            <cfloop array="#departmentList#" index="dept">
                                <option value="#dept#">#dept#</option>
                            </cfloop>
                        </select>
                        </cfoutput>
                    </td>
                </tr>
                <tr>
                    <td><strong>Is Active</strong></td>
                    <td>
                        <select name="isActive">
                            <option value="1">Active</option>
                            <option value="0">Inactive</option>
                        </select>
                    </td>
                </tr>
            </table>
            <input type="submit" value="Add Brand">
            <button type="button" class="edit-btn cancel-btn" onclick="toggleAddMember(false)">Cancel</button>
        </form>
    </div>
</cfif>

<!--- Edit Member Section: Always hidden by default, shown by JS --->
<div id="editMemberForm" style="display:none;">
    <h3>Edit Member</h3>
    <form class="add-form" method="post">
        <input type="hidden" name="editId" id="editId">
        <table>
            <tr>
                <td><strong>Name</strong></td>
                <td><input type="text" name="editName" id="editName" required></td>
            </tr>
            <tr>
                <td><strong>Department</strong></td>
                <td>
                    <cfoutput>
                    <select name="editCategory" id="editCategory" required>
                        <cfloop array="#departmentList#" index="dept">
                            <option value="#dept#">#dept#</option>
                        </cfloop>
                    </select>
                    </cfoutput>
                </td>
            </tr>
            <tr>
                <td><strong>Is Active</strong></td>
                <td>
                    <select name="editIsActive" id="editIsActive">
                        <option value="1">Active</option>
                        <option value="0">Inactive</option>
                    </select>
                </td>
            </tr>
        </table>
        <input type="submit" value="Save Changes">
    <button type="button" class="edit-btn cancel-btn" onclick="hideEditMember()">Cancel</button>
    </form>
</div>

<!--- Hide Edit Member area if Cancel is clicked --->

<cfif structKeyExists(form, "cancelEdit")>
    <cflocation url="#cgi.script_name#" addtoken="false">
    <cfabort>
</cfif>

<!--- Add Brand Logic --->
<cfif structKeyExists(form, "addBrand")>
    <cfset newBrand = {"id" = 0, "name" = form.name, "category" = form.category, "isActive" = form.isActive}>
    <cfset newBrandJson = serializeJSON(newBrand)>
    <cfhttp url="https://www.chriscalver.com/myapp2/api/Brand" method="post" result="addResult" charset="utf-8">
        <cfhttpparam type="header" name="accept" value="text/plain">
        <cfhttpparam type="header" name="Content-Type" value="application/json">
        <cfhttpparam type="body" value="#newBrandJson#">
    </cfhttp>
    <cflocation url="#cgi.script_name#" addtoken="false">
</cfif>


<!--- Edit Member Logic (Save Changes) --->
<cfif structKeyExists(form, "editId") and structKeyExists(form, "editName") and structKeyExists(form, "editCategory") and structKeyExists(form, "editIsActive")>
    <cfset updatedBrand = {
        "id" = form.editId,
        "name" = form.editName,
        "category" = form.editCategory,
        "isActive" = form.editIsActive
    }>
    <cfset updatedBrandJson = serializeJSON(updatedBrand)>
    <cfhttp url="https://www.chriscalver.com/myapp2/api/Brand?id=#form.editId#" method="put" result="editResult" charset="utf-8">
        <cfhttpparam type="header" name="accept" value="application/json">
        <cfhttpparam type="header" name="Content-Type" value="application/json">
        <cfhttpparam type="body" value="#updatedBrandJson#">
    </cfhttp>
    <cflocation url="#cgi.script_name#" addtoken="false">
</cfif>

<!--- Delete Brand Logic --->
<cfif structKeyExists(form, "deleteIndex")>
    <cfset delBrand = brandData[form.deleteIndex]>
    <cfset identifier = delBrand["id"]>
    <cfhttp url="https://www.chriscalver.com/myapp2/api/Brand/#identifier#" method="delete" result="deleteResult">
    </cfhttp>
    <cflocation url="#cgi.script_name#" addtoken="false">
</cfif>


<!-- Only redirect after Add, Delete, or Cancel actions -->
<cfif structKeyExists(form, "addBrand") or structKeyExists(form, "deleteIndex") or structKeyExists(form, "cancelEdit")>
    <cflocation url="#cgi.script_name#" addtoken="false">
    <cfabort>
</cfif>


