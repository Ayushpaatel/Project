#!/bin/bash
# Hotel Management System - Project Cleanup & Reorganization Script
# This script will clean up unnecessary files/folders, move Java files to correct locations, and prepare for a clean build.

set -e

PROJECT_DIR="/Users/ayushpatel/Desktop/Project"
cd "$PROJECT_DIR"

echo "🔹 Cleaning up unnecessary files and folders..."

# Remove macOS system files
rm -f .DS_Store
rm -f build/.DS_Store
rm -f build/war/.DS_Store
rm -f hotel-website-fixed/.DS_Store

# Remove empty or broken folders
find src/com/hotel/dao -type f -empty -delete 2>/dev/null || true
find src/com/hotel/models -type f -empty -delete 2>/dev/null || true
find src/com/hotel/servlet -type f -empty -delete 2>/dev/null || true
find src/com/hotel/util -type f -empty -delete 2>/dev/null || true

# Remove empty folders
find src/com/hotel/dao -type d -empty -delete 2>/dev/null || true
find src/com/hotel/models -type d -empty -delete 2>/dev/null || true
find src/com/hotel/servlet -type d -empty -delete 2>/dev/null || true
find src/com/hotel/util -type d -empty -delete 2>/dev/null || true

# Remove UI if not a directory
if [ ! -d UI ]; then
  rm -f UI
fi

# Remove old build artifacts
rm -rf build/classes/*
rm -rf build/war/*

# Move Java files to correct locations
mkdir -p src/com/hotel/models
mkdir -p src/com/hotel/dao
mkdir -p src/com/hotel/servlet
mkdir -p src/com/hotel/util
mkdir -p src/com/hotel/config

mv -f src/User.java src/com/hotel/models/ 2>/dev/null || true
mv -f src/Room.java src/com/hotel/models/ 2>/dev/null || true
mv -f src/Booking.java src/com/hotel/models/ 2>/dev/null || true
mv -f src/Payment.java src/com/hotel/models/ 2>/dev/null || true
mv -f src/Bill.java src/com/hotel/models/ 2>/dev/null || true

mv -f src/UserDAO.java src/com/hotel/dao/ 2>/dev/null || true
mv -f src/BookingDAO.java src/com/hotel/dao/ 2>/dev/null || true
mv -f src/PaymentDAO.java src/com/hotel/dao/ 2>/dev/null || true
mv -f src/BillDAO.java src/com/hotel/dao/ 2>/dev/null || true

mv -f src/RegisterServlet.java src/com/hotel/servlet/ 2>/dev/null || true
mv -f src/LoginServlet.java src/com/hotel/servlet/ 2>/dev/null || true
mv -f src/BookingServlet.java src/com/hotel/servlet/ 2>/dev/null || true
mv -f src/PaymentServlet.java src/com/hotel/servlet/ 2>/dev/null || true
mv -f src/LogoutServlet.java src/com/hotel/servlet/ 2>/dev/null || true
mv -f src/AuthenticationFilter.java src/com/hotel/servlet/ 2>/dev/null || true

mv -f src/PasswordUtil.java src/com/hotel/util/ 2>/dev/null || true
# Legacy files removed from project:
# - DBConnection.java
# - jdbc.java

# Clean up any empty folders again
find src/com/hotel/dao -type d -empty -delete 2>/dev/null || true
find src/com/hotel/models -type d -empty -delete 2>/dev/null || true
find src/com/hotel/servlet -type d -empty -delete 2>/dev/null || true
find src/com/hotel/util -type d -empty -delete 2>/dev/null || true

# Recreate build folders
mkdir -p build/classes
mkdir -p build/war/WEB-INF/classes
mkdir -p build/war/WEB-INF/lib

echo "✅ Cleanup and reorganization complete."
echo "You can now recompile and redeploy the project."
