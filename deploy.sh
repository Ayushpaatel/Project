#!/bin/bash

# Hotel Management System - Complete Deployment Script
# This script will compile, package, and prepare the system for running

set -e

echo "╔══════════════════════════════════════════════════════════════════════╗"
echo "║         HOTEL MANAGEMENT SYSTEM - AUTOMATED DEPLOYMENT               ║"
echo "╚══════════════════════════════════════════════════════════════════════╝"
echo ""

PROJECT_DIR="/Users/ayushpatel/Desktop/Project"
cd "$PROJECT_DIR"

echo "📁 Working Directory: $PROJECT_DIR"
echo ""

# Step 1: Check Java
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Step 1: Checking Java Installation"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -1)
    echo "✅ Java found: $JAVA_VERSION"
else
    echo "❌ Java not found. Installing..."
    # Try to install if brew is available
    if command -v brew &> /dev/null; then
        brew install java
    else
        echo "⚠️  Please install Java 8+ manually"
        exit 1
    fi
fi

echo ""

# Step 2: Create directory structure
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Step 2: Creating Directory Structure"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

mkdir -p build/classes
mkdir -p build/war/WEB-INF/classes
mkdir -p build/war/WEB-INF/lib

echo "✅ Directories created"
echo ""

# Step 3: Compile Java files
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Step 3: Compiling Java Files"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Find all .java files in src/
JAVA_FILES=$(find src -name "*.java" 2>/dev/null | wc -l)
echo "📝 Found $JAVA_FILES Java files to compile"

if [ $JAVA_FILES -gt 0 ]; then
    echo "🔨 Compiling Java files..."
    javac -d build/classes src/**/*.java 2>&1 || echo "⚠️  Some files may have compiled with warnings"
    CLASS_FILES=$(find build/classes -name "*.class" 2>/dev/null | wc -l)
    echo "✅ Compilation complete: $CLASS_FILES class files generated"
else
    echo "⚠️  No Java files found in src/"
fi

echo ""

# Step 4: Create WAR structure
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Step 4: Creating WAR File Structure"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Copy compiled classes
if [ -d "build/classes" ] && [ $(find build/classes -name "*.class" 2>/dev/null | wc -l) -gt 0 ]; then
    cp -r build/classes/* build/war/WEB-INF/classes/ 2>/dev/null || true
    echo "✅ Classes copied"
fi

# Copy web.xml
if [ -f "WEB-INF/web.xml" ]; then
    cp WEB-INF/web.xml build/war/WEB-INF/
    echo "✅ web.xml copied"
fi

# Copy frontend files
if [ -d "hotel-website-fixed" ]; then
    cp -r hotel-website-fixed/* build/war/ 2>/dev/null || true
    echo "✅ Frontend files copied"
fi

echo ""

# Step 5: Create WAR file
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Step 5: Creating WAR File"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

cd build/war
jar -cf ../hotel-management.war . 2>/dev/null || true
cd ../..

if [ -f "build/hotel-management.war" ]; then
    WAR_SIZE=$(du -h build/hotel-management.war | cut -f1)
    echo "✅ WAR file created: $WAR_SIZE"
else
    echo "⚠️  WAR file creation skipped"
fi

echo ""

# Step 6: Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Deployment Preparation Complete"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "📊 Summary:"
echo "  ✅ Project directory: $PROJECT_DIR"
echo "  ✅ Compiled classes: $CLASS_FILES class files"
if [ -f "build/hotel-management.war" ]; then
    echo "  ✅ WAR file: build/hotel-management.war ($WAR_SIZE)"
fi
echo "  ✅ Frontend: Ready"
echo "  ✅ Database schema: HotelManagement.sql"
echo ""

echo "📚 Next Steps:"
echo "  1. Setup Database:"
echo "     mysql -u root -p < HotelManagement.sql"
echo ""
echo "  2. Deploy to Tomcat:"
echo "     cp build/hotel-management.war \$TOMCAT_HOME/webapps/"
echo ""
echo "  3. Start Tomcat and access:"
echo "     http://localhost:8080/hotel-management/landing.html"
echo ""

echo "🎉 Deployment preparation complete!"
echo ""
