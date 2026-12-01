# Category Selector Popup Unification Plan

## Goal

Use one reusable Flutter category picker with popup behavior across pages that let users choose a destination category. Keep each page's existing selection, validation, filtering, and submission behavior.

## Scope audit

| Page / feature | Current UI | Planned treatment |
| --- | --- | --- |
| Contributor profile: destination submission/approval form (`contributor_destination_form_view.dart`) | `DropdownButtonFormField<int>` | Use the shared single-select popup; preserve category ID and required-field validation. |
| Destination exploration filter (`exploration_filter_modal.dart`) | Inline multi-select category chips in the filter sheet | Use the shared multi-select popup; preserve draft selection, All/reset behavior, counts, and Apply flow. |
| My profile: full gallery (`gallery_view.dart`) | Compact `PopupMenuButton<String>` with hard-coded categories | Use the shared selector and retain the compact filter icon. |
| Profile home: gallery preview (`profile_gallery_preview.dart`) | Inline horizontal category chips | Use the shared selector; preserve the callback and displayed photos. |
| Feeds: another traveler's gallery (`feed_other_user_gallery_preview.dart`) | Inline horizontal category chips | Use the shared selector; preserve the photo count and active filter. |
| Other category-like dropdowns | Mission destination, prices, transport, event destination, and sorting | Exclude: these select other data or sort order, not a destination category. |
| React web reference (`viaja_react`) | Existing menus; add-destination dialog displays tags, not a category selector | Use as interaction reference. No web code change is needed for the reported Flutter inconsistency. |
| Laravel API (`viaja_laravel`) | Supplies category IDs and validates submitted data | No backend change is needed; the Flutter form keeps sending the existing category ID. |

## Reusable component design

- Add a generic component under `viaja_flutter/lib/core/widgets/` with one-select and multi-select modes.
- Accept options, selected values, labels, and callbacks; keep page state and API behavior in the existing features.
- Keep the full selector for forms and filters, with a compact mode for the gallery toolbar.
- Provide an All option and selection summary so galleries and filters can keep their existing copy.

## Implementation sequence

1. Add the shared selector.
2. Migrate the destination form, exploration filter, profile galleries, and feeds gallery.
3. Update widget tests for the popup interactions and run focused profile, feeds, and exploration tests plus analysis.

## Acceptance criteria

- Every in-scope category selector uses the shared popup control.
- Existing single-select, multi-select, All/reset, filtering, and required validation behavior remains intact.
- Destination submission continues to send its selected category ID to the existing API.
- Unrelated destination, price, transport, event, and sort selectors are unchanged.
