// Category tree for the TreeSelect boxes of screens 3.1 and 3.2, built from the flat rows of
// GET /api/lookups/categories. A subcategory shows as a breadcrumb, "Development › Web Development",
// as Udemy writes it (spec 9.7).
//
// parentsSelectable is false in the dialog of screen 3.1, where a course must sit in a subcategory
// (candidate C29 of the data dictionary, error 51007), and true in the filter of screen 3.2, where a
// top level category takes in all of its subcategories (spec 9.4).
export function categoryTree(rows, { parentsSelectable = false } = {}) {
  const names = new Map(rows.map((row) => [row.CategoryID, row.Name]));
  const children = new Map();
  for (const row of rows) {
    if (row.ParentCategoryID !== null) {
      if (!children.has(row.ParentCategoryID)) children.set(row.ParentCategoryID, []);
      children.get(row.ParentCategoryID).push({
        title: row.Name,
        value: row.CategoryID,
        path: `${names.get(row.ParentCategoryID) ?? row.ParentCategoryID} › ${row.Name}`,
      });
    }
  }
  return rows
    .filter((row) => row.ParentCategoryID === null)
    .map((row) => ({
      title: row.Name,
      value: row.CategoryID,
      path: row.Name,
      selectable: parentsSelectable,
      children: children.get(row.CategoryID) ?? [],
    }));
}
