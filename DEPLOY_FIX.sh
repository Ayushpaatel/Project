#!/bin/bash

echo "🔧 FIXING TOMCAT DEPLOYMENT ISSUE..."
echo ""

# Find Tomcat installation
echo "🔍 Finding Tomcat installation..."
TOMCAT_PATH=$(brew list tomcat 2>/dev/null | grep bin/catalina.sh | head -1 | xargs dirname | xargs dirname)

if [ -z "$TOMCAT_PATH" ]; then
    TOMCAT_PATH="/usr/local/Cellar/tomcat"
    if [ ! -d "$TOMCAT_PATH" ]; then
        echo "❌ Tomcat not found. Installing..."
        brew install tomcat
        TOMCAT_PATH="/usr/local/Cellar/tomcat"
    fi
fi

# Get latest Tomcat version
TOMCAT_VERSION=$(ls -d $TOMCAT_PATH/*/ 2>/dev/null | tail -1 | xargs basename)
TOMCAT_HOME="$TOMCAT_PATH/$TOMCAT_VERSION/libexec"

echo "✅ Found Tomcat at: $TOMCAT_HOME"
echo ""

# Set CATALINA_HOME
export CATALINA_HOME="$TOMCAT_HOME"
echo "📍 CATALINA_HOME=$CATALINA_HOME"
echo ""

# Stop Tomcat if running
echo "🛑 Stopping Tomcat..."
$TOMCAT_HOME/bin/shutdown.sh 2>/dev/null || true
sleep 3

# Clean old deployment
echo "🧹 Cleaning old deployment..."
rm -rf $TOMCAT_HOME/webapps/hotel-management* 2>/dev/null || true

# Check if WAR exists
cd /Users/ayushpatel/Desktop/Project

if [ ! -f "build/war/hotel-management.war" ]; then
    echo "⚠️  WAR file not found. Creating it now..."
    
    # Create WAR structure
    mkdir -p build/war/WEB-INF/{classes,lib}
    
    # Copy files
    if [ -d "build/classes" ]; then
        cp -r build/classes/* build/war/WEB-INF/classes/ 2>/dev/null || true
    fi
    
    if [ -f "WEB-INF/web.xml" ]; then
        cp WEB-INF/web.xml build/war/WEB-INF/
    fi
    
    if [ -d "hotel-website-fixed" ]; then
        cp -r hotel-website-fixed/* build/war/ 2>/dev/null || true
    fi
    
    # Create WAR
    cd build/war
    jar -cvf hotel-management.war . > /dev/null 2>&1
    cd /Users/ayushpatel/Desktop/Project
    echo "✅ WAR file created"
fi

# Deploy to Tomcat
echo "📦 Deploying WAR file..."
echo "   From: $(pwd)/build/war/hotel-management.war"
echo "   To: $TOMCAT_HOME/webapps/"

cp build/war/hotel-management.war $TOMCAT_HOME/webapps/
echo "✅ WAR deployed"
echo ""

# Start Tomcat
echo "🚀 Starting Tomcat..."
$TOMCAT_HOME/bin/startup.sh
sleep 5

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "✅ DEPLOYMENT COMPLETE"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""
echo "📍 Access application at:"
echo "   http://localhost:8080/hotel-management/"
echo ""
echo "📝 Tomcat logs:"
echo "   tail -f $TOMCAT_HOME/logs/catalina.out"
echo ""
