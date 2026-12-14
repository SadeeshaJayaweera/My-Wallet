# Categories & Tags

## Overview

Phase 5 implements category and tag management, subcategories, and safe category deletion/merging with transaction reassignment.

## Components

- **`WalletCore/Categories`**:
  - `CategoryMerger`: reassigns all transactions from a deleted/merged category to a destination category (or uncategorized) before deleting the source category.
- **`WalletTrack/Features/Categories`**:
  - `CategoriesAndTagsViewModel`: `@Observable @MainActor` view model for loading, saving, merging, and deleting categories and tags.
  - `CategoriesListView`: displays categories and tags with swipe-to-delete support.
