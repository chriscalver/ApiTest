<!--- Link to external CSS file --->
<link rel="stylesheet" type="text/css" href="style.css">

<!--- API GET: Fetch Brand Data --->
<cfhttp url="https://www.chriscalver.com/myapp2/api/Brand" method="get" result="brandResult" />
<cfset brandData = deserializeJSON(brandResult.fileContent) />
<cfset brandCount = arrayLen(brandData)>



<!--- Brand Table Display --->
<cfoutput>
<h1 style="display:flex;align-items:center;gap:16px;">
    <img src="https://cdn-icons-png.flaticon.com/512/9814/9814108.png" alt="ColdFusion Icon" style="height:100px;width:100px;vertical-align:middle;">
    Coldfusion API Example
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
        <tr>
            <!--- Table Data: Move 'name' to the left --->
            <td>#brand["name"]#</td>
            <cfloop collection="#brand#" item="col">
                <cfif col NEQ "name">
                    <td>#brand[col]#</td>
                </cfif>
            </cfloop>
            <td>
                <!--- Edit Button: submits editId to show Edit Member section --->
                <form method="post" style="display:inline;">
                    <input type="hidden" name="editId" value="#brand.id#">
                    <input type="submit" class="edit-btn" value="Edit">
                </form>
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

<!-- Add Member Toggle Button and Hidden Form -->
<button type="button" class="edit-btn" style="margin-top:24px;" onclick="document.getElementById('addMemberForm').style.display='block'; this.style.display='none';">Add new Member</button>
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
                <td><input type="text" name="category" required></td>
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
            <button type="button" class="edit-btn" style="background:#6c757d;" onclick="document.getElementById('addMemberForm').style.display='none'; document.querySelector('button[onclick*=addMemberForm]').style.display='inline-block';">Cancel</button>

    </form>
    <!-- Cancel Button: outside form, hides add member area -->
</div>

<!--- Edit Member Section: Only display if Edit button is clicked --->
<cfif structKeyExists(form, "editId")>
<br><br>
<h3>Edit Member</h3>
<form class="add-form" method="post">
    <table>
        <tr>
            <td><strong>Name</strong></td>
            <td><input type="text" name="editName" required></td>
        </tr>
        <tr>
            <td><strong>Department</strong></td>
            <td><input type="text" name="editCategory" required></td>
        </tr>
        <tr>
            <td><strong>Is Active</strong></td>
            <td>
                <select name="editIsActive">
                    <option value="1">Active</option>
                    <option value="0">Inactive</option>
                </select>
            </td>
        </tr>
    </table>
    <input type="submit" value="Save Changes" disabled>
    <button type="button" class="edit-btn" style="background:#6c757d;" onclick="window.location.href=window.location.pathname;">Cancel</button>
</form>


</cfif>

<!--- Hide Edit Member area if Cancel is clicked --->

<cfif structKeyExists(form, "cancelEdit")>
    <cflocation url="#cgi.script_name#" addtoken="false">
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

<!--- Delete Brand Logic --->
<cfif structKeyExists(form, "deleteIndex")>
    <cfset delBrand = brandData[form.deleteIndex]>
    <cfset identifier = delBrand["id"]>
    <cfhttp url="https://www.chriscalver.com/myapp2/api/Brand/#identifier#" method="delete" result="deleteResult">
    </cfhttp>
    <cflocation url="#cgi.script_name#" addtoken="false">
</cfif>


