<!--- API GET: Fetch Brand Data --->
<cfhttp url="https://www.chriscalver.com/myapp2/api/Brand" method="get" result="brandResult" />
<cfset brandData = deserializeJSON(brandResult.fileContent) />
<cfset brandCount = arrayLen(brandData)>



<!--- Brand Table Display --->
<cfoutput>
<h3>Brand API Data</h3>
<table border="1" cellpadding="5" cellspacing="0">
    <tr>
        <!--- Table Headers --->
        <cfset firstBrand = brandData[1]>
        <cfloop collection="#firstBrand#" item="col">
            <th>#col#</th>
        </cfloop>
        <th>Actions</th>
    </tr>
    <cfloop from="1" to="#brandCount#" index="i">
        <cfset brand = brandData[i]>
        <tr>
            <cfloop collection="#brand#" item="col">
                <td>#brand[col]#</td>
            </cfloop>
            <td>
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


<!--- Add Brand Form --->
<h3>Add Brand</h3>
<form method="post">
    <input type="hidden" name="addBrand" value="1">
    <table>
        <tr>
            <td><strong>Name</strong></td>
            <td><input type="text" name="name" required></td>
        </tr>
        <tr>
            <td><strong>Category</strong></td>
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
</form>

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


