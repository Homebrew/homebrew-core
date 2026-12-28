class NetsurfBuildsystem < Formula
  desc "Makefiles shared by NetSurf projects"
  homepage "https://www.netsurf-browser.org/"
  url "https://download.netsurf-browser.org/libs/releases/buildsystem-1.11.tar.gz"
  sha256 "966fca7ec1a27b471dd1ae691d9a2b46f87e61ac9b5b75e58c0116883a8de7b7"
  license "MIT"
  compatibility_version 1
  head "git://git.netsurf-browser.org/buildsystem.git", branch: "master"

  livecheck do
    url "https://download.netsurf-browser.org/libs/releases/"
    regex(/href=.*?buildsystem[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "cb08db6c918ab8a9558953221c25feec252e3c327be375ae53212b0f3be9f2b3"
    sha256 cellar: :any_skip_relocation, all: "389001627d6369304fc082fbd32d694f7dc7dae188ba54f32df7580c926dcc5a"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"

    # Consistently replace /usr/local with HOMEBREW_PREFIX for reproducible bottles
    inreplace pkgshare/"makefiles/Makefile.tools", "/usr/local", HOMEBREW_PREFIX
  end

  test do
    (testpath/"src").mkpath

    (testpath/"Makefile").write <<~MAKE
      COMPONENT := hello
      COMPONENT_VERSION := 0.1.0
      COMPONENT_TYPE ?= binary
      include $(NSSHARED)/makefiles/Makefile.tools
      include $(NSBUILD)/Makefile.top
      INSTALL_ITEMS := $(INSTALL_ITEMS) /bin:$(BUILDDIR)/$(COMPONENT)
    MAKE

    (testpath/"src/Makefile").write <<~MAKE
      DIR_SOURCES := main.c
      include $(NSBUILD)/Makefile.subdir
    MAKE

    (testpath/"src/main.c").write <<~C
      #include <stdio.h>
      int main() {
        printf("Hello, world!");
        return 0;
      }
    C

    args = %W[
      NSSHARED=#{pkgshare}
      PREFIX=#{testpath}
    ]

    system "make", "install", *args
    assert_equal "Hello, world!", shell_output(testpath/"bin/hello")
  end
end
