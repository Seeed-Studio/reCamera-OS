################################################################################
#
# sscma-node
#
################################################################################

SSCMA_NODE_VERSION = 0.2.6
SSCMA_NODE_SITE = https://github.com/Seeed-Studio/sscma-example-sg200x
SSCMA_NODE_SITE_METHOD = git
SSCMA_NODE_GIT_SUBMODULES = YES
SSCMA_NODE_LICENSE = Apache-2.0
SSCMA_NODE_DEPENDENCIES = host-nodejs mosquitto libhv alsa-lib

# Configure step: prepare the build environment and run CMake to configure the build
define SSCMA_NODE_CONFIGURE_CMDS
	mkdir -p $(@D)/solutions/sscma-node/build && \
	cd $(@D)/solutions/sscma-node/build && \
	$(BR2_CMAKE) -DSG200X_SDK_PATH=$(shell realpath $(BUILD_DIR)/../../../../) -DSYSROOT=${STAGING_DIR} -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$(TARGET_DIR) ..
endef

# Build step: compile the package using the Makefile in the build directory
define SSCMA_NODE_BUILD_CMDS
    $(MAKE) -C $(@D)/solutions/sscma-node/build
endef

# Install step: copy the built files to the target directory
define SSCMA_NODE_INSTALL_TARGET_CMDS

	# Create the necessary directories for node-red
	mkdir -p $(TARGET_DIR)/home/recamera/.node-red/node_modules

	# Install npm packages strictly as pinned by package-lock.json (see
	# package-lock.json / package.json in this directory). npm ci refuses to
	# run if package.json and the lockfile disagree, so a version bump of one
	# of the six modules has to be done in both files together.
	cp $(SSCMA_NODE_PKGDIR)/package.json $(SSCMA_NODE_PKGDIR)/package-lock.json $(TARGET_DIR)/home/recamera/.node-red/
	$(NPM) ci --prefix $(TARGET_DIR)/home/recamera/.node-red --no-audit --no-update-notifier --no-fund --omit=dev --engine-strict

	# Install the executable file
	$(INSTALL) -D -m 0755 $(@D)/solutions/sscma-node/build/sscma-node $(TARGET_DIR)/usr/local/bin/sscma-node

	# Copy other files from the source directory to the target directory
	cp -r $(@D)/solutions/sscma-node/rootfs/* $(TARGET_DIR)/


endef

$(eval $(generic-package))
